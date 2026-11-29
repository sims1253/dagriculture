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
ref_random_graph <- function(
  n,
  m,
  acyclic = TRUE,
  parallel = 0.2,
  self_loops = 0L,
  gates = 0.3
) {
  ids <- paste0("v", seq_len(n))
  nodes <- lapply(ids, function(id) {
    list(
      id = id,
      kind = "k",
      label = NULL,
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
    function(eid, f, t) list(id = eid, from = f, to = t, type = "data", metadata = list()),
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
            id = gid,
            edge_id = eid,
            status = if (stats::runif(1) < 0.4) "resolved" else "pending",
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

# The outcome of a call: its value, or the class, message and details of the
# error it raised. Comparing outcomes compares both the happy path and the
# refusals.
ref_outcome <- function(expr) {
  tryCatch(
    list(ok = TRUE, value = expr),
    error = function(e) {
      list(
        ok = FALSE,
        class = class(e)[[1]],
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

# Damage a valid random graph in one of several ways the validator must
# notice (or, for the harmless variants, must accept).
ref_damage_graph <- function(graph) {
  if (length(graph$edges) == 0) {
    return(graph)
  }
  k <- sample.int(length(graph$edges), 1)
  eid <- names(graph$edges)[[k]]
  how <- sample(
    c(
      "dangling_from", "dangling_to", "self_loop", "no_from", "atomic_edge",
      "null_edge", "na_from", "vector_from", "named_from", "partial_name",
      "factor_from", "dangling_gate", "malformed_gate", "na_gate",
      "vector_gate", "none"
    ),
    1
  )
  switch(
    how,
    dangling_from = graph$edges[[eid]]$from <- "ghost",
    dangling_to = graph$edges[[eid]]$to <- "ghost",
    self_loop = graph$edges[[eid]]$to <- graph$edges[[eid]]$from,
    no_from = graph$edges[[eid]]$from <- NULL,
    atomic_edge = graph$edges[[eid]] <- c(from = "v1", to = "v2"),
    null_edge = graph$edges[k] <- list(NULL),
    na_from = graph$edges[[eid]]$from <- NA_character_,
    vector_from = graph$edges[[eid]]$from <- c(graph$edges[[eid]]$from, "v1"),
    named_from = graph$edges[[eid]]$from <- c(src = graph$edges[[eid]]$from),
    partial_name = {
      graph$edges[[eid]]$fromage <- graph$edges[[eid]]$from
      graph$edges[[eid]]$from <- NULL
    },
    factor_from = graph$edges[[eid]]$from <- factor(graph$edges[[eid]]$from),
    dangling_gate = graph$gates[["q_bad"]] <- list(id = "q_bad", edge_id = "ghost", status = "pending"),
    malformed_gate = graph$gates[["q_bad"]] <- list(id = "q_bad", status = "pending"),
    na_gate = graph$gates[["q_bad"]] <- list(id = "q_bad", edge_id = NA_character_),
    vector_gate = graph$gates[["q_bad"]] <- list(id = "q_bad", edge_id = c(eid, eid)),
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
    ref_random_graph(n, m = sample(0:(2 * n + 2), 1), acyclic = is_acyclic)
  })
}

# --- Reference: topological order and the cycle report (the original) ----

ref_topo_order <- function(graph, subset = NULL) {
  index <- ref_adjacency(graph)
  nodes_to_consider <- if (is.null(subset)) names(graph$nodes) else unique(subset)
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
