# Slow, obviously correct reference implementations and a random graph
# generator. The tests in test-reference-equivalence.R compare the package's
# algorithms with these on many seeded random graphs, so that a faster
# algorithm cannot drift from the specified behaviour unnoticed.

# A random graph value assembled directly (bypassing the editing API), so it
# can hold what the API refuses: cycles and self-loops. Node ids are "v1",
# "v2", ...; edge ids "x1", "x2", ... (stored in a shuffled order); gate ids
# "q1", "q2", ... on random edges, some resolved.
#
# - `acyclic = TRUE` draws edges forward in a random permutation of the
#   nodes, so the graph is a DAG.
# - `parallel` is the probability that an edge is duplicated under another id.
# - `self_loops` is the number of self-loop edges added.
# - `decorate` is the probability that each id, label, endpoint, type and
#   status value carries a name, an extra attribute, or both (see
#   ref_decorate()). The editing API stores such values as given, so every
#   function must treat them as the original implementation did.
ref_random_graph <- function(
  n,
  m,
  acyclic = TRUE,
  parallel = 0.2,
  self_loops = 0L,
  gates = 0.3,
  decorate = 0
) {
  deco <- function(x) ref_decorate(x, decorate)
  ids <- paste0("v", seq_len(n))
  nodes <- lapply(ids, function(id) {
    list(
      id = deco(id),
      kind = "k",
      label = if (stats::runif(1) < decorate) deco(paste("label", id)) else NULL,
      params = list(),
      state = "new",
      block_reason = "none",
      metadata = list()
    )
  })
  names(nodes) <- ids

  from <- integer(0)
  to <- integer(0)
  if (n >= 2 && m > 0) {
    rank <- sample.int(n)
    for (k in seq_len(m)) {
      pair <- sample.int(n, 2)
      if (acyclic && rank[pair[[1]]] > rank[pair[[2]]]) {
        pair <- rev(pair)
      }
      reps <- if (stats::runif(1) < parallel) 2L else 1L
      from <- c(from, rep(pair[[1]], reps))
      to <- c(to, rep(pair[[2]], reps))
    }
  }
  if (self_loops > 0 && n >= 1) {
    loops <- sample.int(n, self_loops, replace = TRUE)
    from <- c(from, loops)
    to <- c(to, loops)
  }
  order <- sample.int(length(from))
  from <- from[order]
  to <- to[order]

  edge_ids <- sprintf("x%d", seq_along(from))
  edges <- Map(
    function(eid, f, t) {
      list(id = deco(eid), from = deco(f), to = deco(t), type = deco("data"), metadata = list())
    },
    edge_ids,
    ids[from],
    ids[to]
  )
  edges <- stats::setNames(unname(edges), edge_ids)

  gate_list <- stats::setNames(list(), character(0))
  if (length(edge_ids) > 0 && gates > 0) {
    n_gates <- stats::rbinom(1, length(edge_ids), gates)
    if (n_gates > 0) {
      gated <- sample(edge_ids, n_gates, replace = TRUE)
      gate_ids <- paste0("q", seq_len(n_gates))
      gate_list <- Map(
        function(gid, eid) {
          list(
            id = deco(gid),
            edge_id = deco(eid),
            status = deco(if (stats::runif(1) < 0.4) "resolved" else "pending"),
            metadata = list()
          )
        },
        gate_ids,
        gated
      )
      gate_list <- stats::setNames(unname(gate_list), gate_ids)
    }
  }

  structure(
    list(
      registry = dagri_registry(dagri_kind("k")),
      nodes = nodes,
      edges = edges,
      gates = gate_list,
      version = 0L,
      metadata = list()
    ),
    class = c("dagri_graph", "list")
  )
}

# With probability `p`, give a single string a name, an extra attribute, or
# both, the way a caller's named vector would arrive through the editing API.
ref_decorate <- function(x, p) {
  if (p <= 0 || stats::runif(1) >= p) {
    return(x)
  }
  how <- sample(c("name", "attribute", "both"), 1)
  if (how != "attribute") {
    names(x) <- paste0("nm_", x)
  }
  if (how != "name") {
    attr(x, "note") <- "decorated"
  }
  x
}

# The outcome of a call: its value, or the class, message and details of the
# error it raised. Comparing outcomes compares both the happy path and the
# refusals.
ref_outcome <- function(expr) {
  tryCatch(
    list(ok = TRUE, value = expr),
    error = function(e) {
      list(
        ok = FALSE,
        class = class(e),
        message = conditionMessage(e),
        details = e$details
      )
    }
  )
}

# --- Reference: graph validation (the original per-record loops) ----------

ref_validate_references <- function(graph) {
  node_ids <- names(graph$nodes)
  for (e in graph$edges) {
    if (!is.list(e) || is.null(e$from) || is.null(e$to)) {
      abort_dagri(
        "dagri_error_invalid_argument",
        "`graph$edges` contains a malformed edge (must be a list with `from` and `to`)."
      )
    }
    dangling <- setdiff(c(e$from, e$to), node_ids)
    if (length(dangling) > 0) {
      abort_dagri(
        "dagri_error_invalid_argument",
        sprintf(
          "Edge `%s` references missing node(s): %s.",
          e$id %||% "<unnamed>",
          paste(dangling, collapse = ", ")
        ),
        details = list(edge_id = e$id %||% NA, missing_nodes = dangling)
      )
    }
    if (identical(as.vector(e$from), as.vector(e$to))) {
      abort_dagri(
        "dagri_error_cycle",
        sprintf(
          "Edge `%s` is a self-loop on node %s; an edge must join two different nodes.",
          e$id %||% "<unnamed>",
          e$from
        ),
        details = list(edge_id = e$id %||% NA, cycle_nodes = e$from)
      )
    }
  }
  edge_ids <- names(graph$edges)
  for (g in graph$gates) {
    if (!is.list(g) || is.null(g$edge_id)) {
      abort_dagri(
        "dagri_error_invalid_argument",
        "`graph$gates` contains a malformed gate (must be a list with `edge_id`)."
      )
    }
    if (!g$edge_id %in% edge_ids) {
      abort_dagri(
        "dagri_error_invalid_argument",
        sprintf("Gate `%s` references missing edge: %s.", g$id %||% "<unnamed>", g$edge_id),
        details = list(gate_id = g$id %||% NA, missing_edge_id = g$edge_id)
      )
    }
  }
  invisible(graph)
}

# The original entry-point validator: the structural checks, then the
# per-record reference loops.
ref_validate_graph <- function(graph) {
  if (!is.list(graph) || inherits(graph, "data.frame")) {
    abort_dagri(
      "dagri_error_invalid_argument",
      "`graph` must be a list created by dagri_graph()."
    )
  }
  required_fields <- c("registry", "nodes", "edges", "gates", "version")
  missing_fields <- setdiff(required_fields, names(graph))
  if (length(missing_fields) > 0) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`graph` is missing required fields: %s. Use dagri_graph() to create a valid graph.",
        paste(missing_fields, collapse = ", ")
      )
    )
  }
  component_ok <- c(
    registry = is.list(graph$registry) && !inherits(graph$registry, "data.frame"),
    nodes = is.list(graph$nodes) && !inherits(graph$nodes, "data.frame"),
    edges = is.list(graph$edges) && !inherits(graph$edges, "data.frame"),
    gates = is.list(graph$gates) && !inherits(graph$gates, "data.frame")
  )
  invalid_components <- names(component_ok)[!component_ok]
  if (length(invalid_components) > 0) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`graph` has invalid components: %s.",
        paste(invalid_components, collapse = ", ")
      )
    )
  }
  if (!is.integer(graph$version) || length(graph$version) != 1 || is.na(graph$version)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      "`graph$version` must be a single integer."
    )
  }
  ref_validate_references(graph)
}

# Damage a valid random graph in one of several ways the validator must
# notice (or, for the harmless variants, must accept).
ref_damage_kinds <- c(
  "dangling_from",
  "dangling_to",
  "self_loop",
  "no_from",
  "atomic_edge",
  "null_edge",
  "na_from",
  "vector_from",
  "named_from",
  "partial_name",
  "factor_from",
  "dangling_gate",
  "malformed_gate",
  "na_gate",
  "vector_gate",
  "none"
)

# The damage the validator lets through and the index now treats
# differently from the base (a declared difference, see NEWS): an endpoint
# vector of two or more ids.
ref_declared_damage <- "vector_from"

ref_damage_graph <- function(graph, kinds = ref_damage_kinds) {
  if (length(graph$edges) == 0) {
    return(graph)
  }
  k <- sample.int(length(graph$edges), 1)
  eid <- names(graph$edges)[[k]]
  how <- sample(kinds, 1)
  switch(
    how,
    dangling_from = {
      graph$edges[[eid]]$from <- "ghost"
    },
    dangling_to = {
      graph$edges[[eid]]$to <- "ghost"
    },
    self_loop = {
      graph$edges[[eid]]$to <- graph$edges[[eid]]$from
    },
    no_from = {
      graph$edges[[eid]]$from <- NULL
    },
    atomic_edge = {
      graph$edges[[eid]] <- c(from = "v1", to = "v2")
    },
    null_edge = {
      graph$edges[k] <- list(NULL)
    },
    na_from = {
      graph$edges[[eid]]$from <- NA_character_
    },
    vector_from = {
      graph$edges[[eid]]$from <- c(graph$edges[[eid]]$from, "v1")
    },
    named_from = {
      graph$edges[[eid]]$from <- c(src = graph$edges[[eid]]$from)
    },
    partial_name = {
      graph$edges[[eid]]$fromage <- graph$edges[[eid]]$from
      graph$edges[[eid]]$from <- NULL
    },
    factor_from = {
      graph$edges[[eid]]$from <- factor(graph$edges[[eid]]$from)
    },
    dangling_gate = {
      graph$gates[["q_bad"]] <- list(
        id = "q_bad",
        edge_id = "ghost",
        status = "pending"
      )
    },
    malformed_gate = {
      graph$gates[["q_bad"]] <- list(id = "q_bad", status = "pending")
    },
    na_gate = {
      graph$gates[["q_bad"]] <- list(id = "q_bad", edge_id = NA_character_)
    },
    vector_gate = {
      graph$gates[["q_bad"]] <- list(id = "q_bad", edge_id = c(eid, eid))
    },
    none = NULL
  )
  graph
}

# --- Reference: adjacency maps and traversal (the original loops) --------

ref_adjacency <- function(graph) {
  empty <- function(ids) stats::setNames(rep(list(character(0)), length(ids)), ids)
  node_ids <- names(graph$nodes)
  forward <- empty(node_ids)
  reverse <- empty(node_ids)
  forward_edges <- empty(node_ids)
  reverse_edges <- empty(node_ids)
  for (eid in names(graph$edges)) {
    edge <- graph$edges[[eid]]
    forward[[edge$from]] <- unique(c(forward[[edge$from]], edge$to))
    reverse[[edge$to]] <- unique(c(reverse[[edge$to]], edge$from))
    forward_edges[[edge$from]] <- c(forward_edges[[edge$from]], eid)
    reverse_edges[[edge$to]] <- c(reverse_edges[[edge$to]], eid)
  }
  pending <- empty(names(graph$edges))
  for (gid in names(graph$gates)) {
    gate <- graph$gates[[gid]]
    if (identical(gate$status, "pending")) {
      pending[[gate$edge_id]] <- c(pending[[gate$edge_id]], gid)
    }
  }
  list(
    forward = forward,
    reverse = reverse,
    forward_edges = forward_edges,
    reverse_edges = reverse_edges,
    pending_gate_ids_by_edge = pending
  )
}

# The original traversal: take the head of the stack, skip it if visited,
# otherwise record it and append its neighbours.
ref_dfs <- function(start, neighbors) {
  visited <- character(0)
  stack <- neighbors[[start]]
  while (length(stack) > 0) {
    curr <- stack[1]
    stack <- stack[-1]
    if (!curr %in% visited) {
      visited <- c(visited, curr)
      stack <- c(stack, neighbors[[curr]])
    }
  }
  visited
}

# A seeded batch of random graphs: DAGs and cyclic graphs of several sizes,
# with parallel edges and gates.
ref_graph_batch <- function(seed, count = 60, acyclic = NA) {
  set.seed(seed)
  lapply(seq_len(count), function(i) {
    n <- sample(c(1:8, 15, 40), 1)
    is_acyclic <- if (is.na(acyclic)) stats::runif(1) < 0.6 else acyclic
    decorate <- if (i %% 2 == 0) 0.4 else 0
    ref_random_graph(n, m = sample(0:(2 * n + 2), 1), acyclic = is_acyclic, decorate = decorate)
  })
}

# --- Reference: topological order and the cycle report (the original) ----

ref_topo_order <- function(graph, subset = NULL) {
  ref_validate_graph(graph)
  index <- ref_adjacency(graph)
  nodes_to_consider <- if (is.null(subset)) {
    names(graph$nodes)
  } else {
    # Unchanged since the base, so the package's copy is the original.
    dagri_validate_node_ids(graph, subset, arg = "subset")
  }
  if (length(nodes_to_consider) == 0) {
    return(character(0))
  }
  in_degree <- stats::setNames(integer(length(nodes_to_consider)), nodes_to_consider)
  for (nid in nodes_to_consider) {
    in_degree[nid] <- sum(index$reverse[[nid]] %in% nodes_to_consider)
  }
  queue <- names(in_degree)[in_degree == 0]
  order <- character(0)
  while (length(queue) > 0) {
    u <- queue[1]
    queue <- queue[-1]
    order <- c(order, u)
    for (v in index$forward[[u]]) {
      if (v %in% nodes_to_consider) {
        in_degree[v] <- in_degree[v] - 1L
        if (in_degree[v] == 0) {
          queue <- c(queue, v)
        }
      }
    }
  }
  stuck <- setdiff(nodes_to_consider, order)
  if (length(stuck) > 0) {
    reaches_itself <- function(start) {
      seen <- character(0)
      frontier <- intersect(index$forward[[start]], stuck)
      while (length(frontier) > 0) {
        if (start %in% frontier) {
          return(TRUE)
        }
        seen <- union(seen, frontier)
        frontier <- setdiff(intersect(unlist(index$forward[frontier]), stuck), seen)
      }
      FALSE
    }
    cycle_nodes <- stuck[vapply(stuck, reaches_itself, logical(1))]
    abort_dagri(
      "dagri_error_cycle",
      sprintf(
        "Graph contains a cycle involving nodes: %s.",
        paste(cycle_nodes, collapse = ", ")
      ),
      details = list(cycle_nodes = cycle_nodes)
    )
  }
  order
}

# --- Reference: state derivation and planning (the original loops) -------

ref_recompute_state <- function(graph) {
  ref_validate_graph(graph)
  index <- ref_adjacency(graph)
  for (n_id in ref_topo_order(graph)) {
    up_edges <- graph$edges[index$reverse_edges[[n_id]]]
    is_upstream_blocked <- FALSE
    for (e in up_edges) {
      if (graph$nodes[[e$from]]$state != "ready") {
        is_upstream_blocked <- TRUE
        break
      }
    }
    if (is_upstream_blocked) {
      graph$nodes[[n_id]]$state <- "blocked"
      graph$nodes[[n_id]]$block_reason <- "upstream_blocked"
      next
    }
    pending <- unlist(
      lapply(index$reverse_edges[[n_id]], function(eid) index$pending_gate_ids_by_edge[[eid]])
    )
    if (length(pending) > 0) {
      graph$nodes[[n_id]]$state <- "blocked"
      graph$nodes[[n_id]]$block_reason <- "gate"
      next
    }
    graph$nodes[[n_id]]$state <- "ready"
    graph$nodes[[n_id]]$block_reason <- "none"
  }
  graph
}

ref_target_closure <- function(graph, targets = NULL) {
  ref_validate_graph(graph)
  if (is.null(targets)) {
    return(names(graph$nodes))
  }
  targets <- dagri_validate_node_ids(graph, targets, arg = "targets")
  index <- ref_adjacency(graph)
  all_targets <- character(0)
  for (target in targets) {
    all_targets <- unique(c(all_targets, target, ref_dfs(target, index$reverse)))
  }
  all_targets
}

ref_terminal <- function(graph, targets = NULL) {
  ref_validate_graph(graph)
  index <- ref_adjacency(graph)
  scoped <- ref_target_closure(graph, targets)
  terminal <- character(0)
  for (node_id in scoped) {
    if (length(intersect(index$forward[[node_id]], scoped)) == 0) {
      terminal <- c(terminal, node_id)
    }
  }
  unique(terminal)
}

ref_pending_gates <- function(graph, scoped) {
  if (length(scoped) == 0 || length(graph$gates) == 0) {
    return(character(0))
  }
  pending <- character(0)
  for (gate in graph$gates) {
    if (gate$status != "pending") {
      next
    }
    edge <- graph$edges[[gate$edge_id]]
    if (is.null(edge)) {
      abort_dagri(
        "dagri_error_not_found",
        sprintf("Missing edge: %s.", gate$edge_id),
        details = list(edge_id = gate$edge_id)
      )
    }
    if (edge$to %in% scoped) {
      pending <- c(pending, gate$id)
    }
  }
  pending
}

ref_external_blocked <- function(graph, targets, topo_order, external_holds) {
  empty <- stats::setNames(list(), character(0))
  if (length(targets) == 0) {
    return(empty)
  }
  index <- ref_adjacency(graph)
  holds_in_scope <- external_holds[intersect(names(external_holds), targets)]
  if (length(holds_in_scope) == 0) {
    return(empty)
  }
  topo_rank <- stats::setNames(seq_along(topo_order), topo_order)
  external_blocked <- empty
  for (node_id in topo_order) {
    if (node_id %in% names(holds_in_scope)) {
      external_blocked[[node_id]] <- holds_in_scope[[node_id]]
      next
    }
    upstream_blockers <- intersect(index$reverse[[node_id]], names(external_blocked))
    if (length(upstream_blockers) == 0) {
      next
    }
    inherited_from <- upstream_blockers[[which.min(topo_rank[upstream_blockers])]]
    external_blocked[[node_id]] <- external_blocked[[inherited_from]]
  }
  if (length(external_blocked) == 0) empty else external_blocked
}

ref_node_status <- function(graph, topo_order, external_blocked) {
  index <- ref_adjacency(graph)
  node_status <- stats::setNames(list(), character(0))
  for (node_id in topo_order) {
    node <- graph$nodes[[node_id]]
    upstream_ids <- index$reverse[[node_id]]
    upstream_not_ready <- vapply(
      upstream_ids,
      function(up_id) graph$nodes[[up_id]]$state != "ready",
      logical(1)
    )
    is_held <- node_id %in% names(external_blocked)
    pending <- unlist(
      lapply(index$reverse_edges[[node_id]], function(eid) index$pending_gate_ids_by_edge[[eid]]),
      use.names = FALSE
    ) %||%
      character(0)
    node_status[[node_id]] <- list(
      state = node$state,
      block_reason = node$block_reason,
      pending_gates = pending,
      external_hold = if (is_held) external_blocked[[node_id]] else NULL,
      upstream_blockers = upstream_ids[upstream_not_ready],
      eligible = node$state == "ready"
    )
  }
  node_status
}

ref_plan <- function(graph, targets = NULL, external_holds = list()) {
  ref_validate_graph(graph)
  # Unchanged since the base, so the package's copy is the original.
  external_holds <- dagri_validate_external_holds(graph, external_holds)
  graph <- ref_recompute_state(graph)
  targets <- ref_target_closure(graph, targets)
  topo <- ref_topo_order(graph, subset = targets)
  eligible <- names(graph$nodes)[vapply(graph$nodes, function(n) n$state == "ready", logical(1))]
  blocked_nodes <- Filter(function(n) n$state == "blocked", graph$nodes)
  all_blocked <- lapply(blocked_nodes, function(n) n$block_reason)
  if (length(all_blocked) == 0) {
    all_blocked <- stats::setNames(list(), character(0))
  }
  blocked_list <- all_blocked[intersect(targets, names(all_blocked))]
  if (length(blocked_list) == 0) {
    blocked_list <- stats::setNames(list(), character(0))
  }
  external_blocked <- ref_external_blocked(graph, targets, topo, external_holds)
  structure(
    list(
      targets = targets,
      topo_order = topo,
      eligible = intersect(targets, eligible),
      blocked = blocked_list,
      external_blocked = external_blocked,
      terminal = ref_terminal(graph, targets),
      pending_gates = ref_pending_gates(graph, targets),
      node_status = ref_node_status(graph, topo, external_blocked)
    ),
    class = c("dagri_plan", "list")
  )
}

# --- Reference: Mermaid rendering (the original) -------------------------

# The original renderer, which grows `lines` one node and one edge at a
# time and looks records up by name.
ref_mermaid <- function(
  graph,
  node_label = NULL,
  node_class = NULL,
  direction = "TD",
  gate_label = NULL,
  include_resolved_gates = FALSE,
  class_defs = character(),
  header = character()
) {
  ref_validate_graph(graph)

  if (
    !is.character(direction) || length(direction) != 1L || is.na(direction) || !nzchar(direction)
  ) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`direction` must be a single non-NA character string, got %s.",
        paste(class(direction), collapse = "/")
      )
    )
  }
  if (is.null(node_label)) {
    node_label <- function(node) node$label %||% node$id
  } else if (!is.function(node_label)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`node_label` must be NULL or a function, got %s.",
        paste(class(node_label), collapse = "/")
      )
    )
  }
  if (is.null(node_class)) {
    node_class <- function(node) node$state %||% NA_character_
  } else if (!is.function(node_class)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`node_class` must be NULL or a function, got %s.",
        paste(class(node_class), collapse = "/")
      )
    )
  }
  if (!is.null(gate_label) && !is.function(gate_label)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`gate_label` must be NULL or a function, got %s.",
        paste(class(gate_label), collapse = "/")
      )
    )
  }
  if (
    !is.logical(include_resolved_gates) ||
      length(include_resolved_gates) != 1L ||
      is.na(include_resolved_gates)
  ) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`include_resolved_gates` must be a single non-NA logical, got %s.",
        paste(class(include_resolved_gates), collapse = "/")
      )
    )
  }
  if (is.null(class_defs)) {
    class_defs <- character()
  }
  if (!is.character(class_defs) || anyNA(class_defs)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        paste0(
          "`class_defs` must be a character vector of Mermaid classDef ",
          "statements without NAs, got %s."
        ),
        paste(class(class_defs), collapse = "/")
      )
    )
  }
  if (is.null(header)) {
    header <- character()
  }
  if (!is.character(header) || anyNA(header)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`header` must be a character vector of single non-NA Mermaid preamble lines, got %s.",
        paste(class(header), collapse = "/")
      )
    )
  }

  lines <- character()
  if (length(header) > 0L) {
    lines <- c(lines, vapply(header, dagri_mermaid_clean_header, character(1)))
  }
  lines <- c(lines, sprintf("flowchart %s", direction))
  if (length(class_defs) > 0L) {
    lines <- c(
      lines,
      sprintf("  %s", vapply(class_defs, dagri_mermaid_sanitize, character(1)))
    )
  }

  # Gates grouped by edge id, in graph insertion order. Pending gates are
  # always collected; resolved gates only when include_resolved_gates is on.
  gates_by_edge <- list()
  for (gate in graph$gates) {
    if (
      identical(gate$status, "pending") ||
        (include_resolved_gates && identical(gate$status, "resolved"))
    ) {
      gates_by_edge[[gate$edge_id]] <- c(gates_by_edge[[gate$edge_id]], list(gate))
    }
  }

  for (node_id in names(graph$nodes)) {
    node <- graph$nodes[[node_id]]
    label_raw <- node_label(node)
    label <- dagri_mermaid_sanitize(label_raw)
    lines <- c(lines, sprintf("  %s[\"%s\"]", node_id, label))

    klass <- node_class(node)
    if (is.character(klass) && length(klass) == 1L && !is.na(klass) && nzchar(klass)) {
      lines <- c(lines, sprintf("  class %s %s", node_id, klass))
    }
  }

  for (edge_id in names(graph$edges)) {
    edge <- graph$edges[[edge_id]]
    included <- gates_by_edge[[edge_id]]
    if (length(included) == 0L) {
      lines <- c(lines, sprintf("  %s --> %s", edge$from, edge$to))
      next
    }
    has_resolved <- any(
      vapply(included, function(gate) identical(gate$status, "resolved"), logical(1))
    )
    if (is.null(gate_label) && !has_resolved) {
      # Historical default: all pending gate ids under one `gate:` prefix,
      # sanitized as a single string. Kept verbatim for byte-compatibility.
      ids <- vapply(included, function(gate) gate$id, character(1))
      annotation <- dagri_mermaid_sanitize(sprintf("gate: %s", paste(ids, collapse = ", ")))
    } else {
      segments <- vapply(
        included,
        function(gate) {
          dagri_mermaid_gate_segment(gate, edge, gate_label, include_resolved_gates)
        },
        character(1)
      )
      annotation <- if (is.null(gate_label)) {
        paste0("gate: ", paste(segments, collapse = ", "))
      } else {
        paste(segments, collapse = ", ")
      }
    }
    lines <- c(lines, sprintf("  %s -- \"%s\" --> %s", edge$from, annotation, edge$to))
  }

  paste0(paste(lines, collapse = "\n"), "\n")
}

# --- Reference: record diff (the original) -------------------------------

# The original diff worker, which looks each shared record up by name.
ref_diff_records <- function(before_map, after_map, common_ids, fields, include_values) {
  changed_ids <- character(0)
  changed_values <- stats::setNames(list(), character(0))

  for (id in common_ids) {
    before_record <- before_map[[id]]
    after_record <- after_map[[id]]

    differing <- fields[
      !vapply(
        fields,
        function(field) identical(before_record[[field]], after_record[[field]]),
        logical(1)
      )
    ]
    if (length(differing) == 0) {
      next
    }

    changed_ids <- c(changed_ids, id)
    if (include_values) {
      changed_values[[id]] <- stats::setNames(
        lapply(
          differing,
          function(field) {
            list(before = before_record[[field]], after = after_record[[field]])
          }
        ),
        differing
      )
    }
  }

  list(changed_ids = changed_ids, values = changed_values)
}

# The original public diff, on the original record worker. The edge map is
# unchanged since the base, so the package's copy is the original.
ref_graph_diff <- function(before, after, include_values = FALSE) {
  ref_validate_graph(before)
  ref_validate_graph(after)
  dagri_validate_flag(include_values, "include_values")

  before_nodes <- names(before$nodes %||% list()) %||% character(0)
  after_nodes <- names(after$nodes %||% list()) %||% character(0)
  before_gates <- names(before$gates %||% list()) %||% character(0)
  after_gates <- names(after$gates %||% list()) %||% character(0)

  before_edge_map <- dagri_edge_map(before$edges %||% list())
  after_edge_map <- dagri_edge_map(after$edges %||% list())
  # Same as dagri_edge_ids() on the same collections: sorted unique keys.
  before_edges <- sort(unique(names(before_edge_map)))
  after_edges <- sort(unique(names(after_edge_map)))

  # intersect() preserves the order of its first argument, so shared ids are
  # compared in `after`'s named-map insertion order and changed_* inherits it.
  node_diff <- ref_diff_records(
    before$nodes %||% list(),
    after$nodes %||% list(),
    intersect(after_nodes, before_nodes),
    c("kind", "label", "params", "state", "block_reason", "metadata"),
    include_values
  )
  edge_diff <- ref_diff_records(
    before_edge_map,
    after_edge_map,
    intersect(names(after_edge_map), before_edges),
    c("from", "to", "type", "metadata"),
    include_values
  )
  gate_diff <- ref_diff_records(
    before$gates %||% list(),
    after$gates %||% list(),
    intersect(after_gates, before_gates),
    c("edge_id", "status", "metadata"),
    include_values
  )

  result <- list(
    added_nodes = setdiff(after_nodes, before_nodes),
    removed_nodes = setdiff(before_nodes, after_nodes),
    added_edges = setdiff(after_edges, before_edges),
    removed_edges = setdiff(before_edges, after_edges),
    added_gates = setdiff(after_gates, before_gates),
    removed_gates = setdiff(before_gates, after_gates),
    changed_nodes = node_diff$changed_ids,
    changed_edges = edge_diff$changed_ids,
    changed_gates = gate_diff$changed_ids
  )
  if (include_values) {
    result$values <- list(
      nodes = node_diff$values,
      edges = edge_diff$values,
      gates = gate_diff$values
    )
  }
  result
}

# --- Reference: node removal (the original) -------------------------------

# The original dagri_remove_node(), which tests every gate against the
# incident edge ids with `%in%`.
ref_remove_node <- function(graph, id) {
  ref_validate_graph(graph)
  dagri_validate_id(id, "id")
  if (!id %in% names(graph$nodes)) {
    abort_dagri("dagri_error_not_found", sprintf("Node %s not found.", id))
  }
  incident_edge_ids <- names(Filter(
    function(edge) identical(edge$from, id) || identical(edge$to, id),
    graph$edges %||% list()
  ))
  if (length(incident_edge_ids) > 0) {
    graph$edges[incident_edge_ids] <- NULL
    gate_ids <- names(Filter(
      function(gate) gate$edge_id %in% incident_edge_ids,
      graph$gates %||% list()
    ))
    if (length(gate_ids) > 0) {
      graph$gates[gate_ids] <- NULL
    }
  }
  graph$nodes[[id]] <- NULL
  graph$version <- graph$version + 1L
  graph
}
