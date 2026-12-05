# Each block compares one algorithm with the slow reference in
# helper-reference-implementations.R on seeded random graphs.
# jarl-ignore-file undesirable_operator: tests unexported helpers via `:::`

describe("dagri_validate_graph() matches the per-record reference", {
  it("accepts and refuses exactly what the reference does", {
    set.seed(20261129)
    for (trial in seq_len(300)) {
      n <- sample(c(1:6, 20, 60), 1)
      graph <- ref_random_graph(n, m = sample(0:(3 * n), 1), acyclic = stats::runif(1) < 0.7)
      if (stats::runif(1) < 0.8) {
        graph <- ref_damage_graph(graph)
      }
      expect_identical(
        ref_outcome(dagri_validate_graph(graph)),
        ref_outcome(ref_validate_references(graph)),
        info = paste("trial", trial)
      )
    }
  })

  it("names the first offending record when several are bad", {
    set.seed(7)
    graph <- ref_random_graph(10, 15)
    graph$edges[[3]]$to <- "ghost_a"
    graph$edges[[9]]$from <- "ghost_b"
    expect_identical(
      ref_outcome(dagri_validate_graph(graph)),
      ref_outcome(ref_validate_references(graph))
    )
  })

  it("reports an earlier dangling edge or gate before a later bytes-encoded record", {
    b <- "\x80"
    Encoding(b) <- "bytes"
    u <- "caf\u00e9"

    g_edge <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node(u, "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge(u, "b", id = "e1") |>
      dagri_add_edge(u, "b", id = "e2")
    g_edge$edges[["e1"]]$to <- "ghost"
    g_edge$edges[["e2"]]$to <- b
    expect_identical(
      ref_outcome(dagri_validate_graph(g_edge)),
      ref_outcome(ref_validate_references(g_edge))
    )
    expect_identical(
      ref_outcome(dagri_validate_graph(g_edge))$class[[1]],
      "dagri_error_invalid_argument"
    )

    g_gate <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge("a", "b", id = u) |>
      dagri_add_gate(u, id = "q1") |>
      dagri_add_gate(u, id = "q2")
    g_gate$gates[["q1"]]$edge_id <- "ghost_edge"
    g_gate$gates[["q2"]]$edge_id <- b
    expect_identical(
      ref_outcome(dagri_validate_graph(g_gate)),
      ref_outcome(ref_validate_references(g_gate))
    )
    expect_identical(
      ref_outcome(dagri_validate_graph(g_gate))$class[[1]],
      "dagri_error_invalid_argument"
    )

    g_key <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node(u, "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge(u, "b", id = "e1")
    names(g_key$nodes)[[2]] <- b
    g_key$edges[["e1"]]$to <- "ghost"
    expect_identical(
      ref_outcome(dagri_validate_graph(g_key)),
      ref_outcome(ref_validate_references(g_key))
    )
  })

  it("preserves class dispatch on classed character fields during validation", {
    registerS3method("c", "dagri_test_id", function(...) "ghost")
    registerS3method("mtfrm", "dagri_test_id", function(x) "ghost")

    g_edge <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge("a", "b", id = "e1")
    g_edge$edges[["e1"]]$from <- structure("a", class = "dagri_test_id")
    expect_identical(
      ref_outcome(dagri_validate_graph(g_edge)),
      ref_outcome(ref_validate_references(g_edge))
    )
    expect_false(ref_outcome(dagri_validate_graph(g_edge))$ok)

    g_gate <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge("a", "b", id = "e1") |>
      dagri_add_gate("e1", id = "q1")
    g_gate$gates[["q1"]]$edge_id <- structure("e1", class = "dagri_test_id")
    expect_identical(
      ref_outcome(dagri_validate_graph(g_gate)),
      ref_outcome(ref_validate_references(g_gate))
    )
    expect_false(ref_outcome(dagri_validate_graph(g_gate))$ok)
  })
})

describe("dagri_validate_graph() reports the record the original loop reports", {
  it("finds the first bad record wherever it is, past unusual valid records", {
    set.seed(31)
    for (trial in seq_len(200)) {
      graph <- ref_random_graph(sample(5:30, 1), sample(10:40, 1), decorate = 0.3)
      for (k in sample(seq_along(graph$edges), sample.int(3, 1))) {
        graph$edges[[k]]$from <- switch(
          sample(c("factor", "named", "dangling", "loop", "null"), 1),
          factor = factor(graph$edges[[k]]$from),
          named = c(src = graph$edges[[k]]$from),
          dangling = "ghost",
          loop = graph$edges[[k]]$to,
          null = NULL
        )
      }
      if (length(graph$gates) > 0 && stats::runif(1) < 0.5) {
        q <- sample(seq_along(graph$gates), 1)
        bad_references <- list("ghost", NULL, factor(names(graph$edges)[[1]]))
        graph$gates[[q]]$edge_id <- sample(bad_references, 1)[[1]]
      }
      expect_identical(
        ref_outcome(dagri_validate_graph(graph)),
        ref_outcome(ref_validate_references(graph)),
        info = paste("trial", trial)
      )
    }
  })
})

describe("the adjacency index matches the original edge-by-edge build", {
  it("builds identical maps on random graphs", {
    for (graph in ref_graph_batch(101)) {
      expect_identical(dagri_adjacency(graph), ref_adjacency(graph))
    }
  })
})

describe("ancestors, descendants and has_path match the original traversal", {
  it("returns the same nodes in the same order, on DAGs and cyclic graphs", {
    for (graph in ref_graph_batch(202)) {
      adj <- ref_adjacency(graph)
      for (id in names(graph$nodes)) {
        expect_identical(dagri_descendants(graph, id), ref_dfs(id, adj$forward))
        expect_identical(dagri_ancestors(graph, id), ref_dfs(id, adj$reverse))
      }
      ids <- names(graph$nodes)
      for (k in seq_len(min(30, length(ids)^2))) {
        pair <- sample(ids, 2, replace = TRUE)
        expect_identical(
          dagri_has_path(graph, pair[[1]], pair[[2]]),
          pair[[2]] %in% ref_dfs(pair[[1]], adj$forward)
        )
      }
    }
  })

  it("refuses graphs with self-loops before traversing", {
    set.seed(203)
    for (i in 1:20) {
      graph <- ref_random_graph(6, 8, self_loops = 1L)
      id <- names(graph$nodes)[[1]]
      expect_error(dagri_descendants(graph, id), class = "dagri_error_cycle")
      expect_error(dagri_has_path(graph, id, id), class = "dagri_error_cycle")
    }
  })
})

describe("dagri_add_edge() refuses exactly the edges that close a cycle", {
  it("agrees with a path search on random DAGs", {
    for (graph in ref_graph_batch(303, acyclic = TRUE)) {
      ids <- names(graph$nodes)
      adj <- ref_adjacency(graph)
      for (k in seq_len(min(20, length(ids)^2))) {
        pair <- sample(ids, 2, replace = TRUE)
        closes_cycle <- pair[[1]] == pair[[2]] || pair[[1]] %in% ref_dfs(pair[[2]], adj$forward)
        outcome <- ref_outcome(dagri_add_edge(graph, pair[[1]], pair[[2]], id = "probe"))
        if (closes_cycle) {
          expect_false(outcome$ok)
          expect_identical(
            outcome$class,
            c("dagri_error_cycle", "rlang_error", "error", "condition")
          )
        } else {
          expect_true(outcome$ok)
          expect_identical(outcome$value$edges[["probe"]]$to, pair[[2]])
        }
      }
    }
  })
})

describe("dagri_topo_order() matches the original Kahn loop", {
  it("returns the same order, or the same cycle error, on random graphs", {
    graphs <- c(ref_graph_batch(404), ref_graph_batch(405, acyclic = FALSE))
    for (graph in graphs) {
      ids <- names(graph$nodes)
      expect_identical(
        ref_outcome(dagri_topo_order(graph)),
        ref_outcome(ref_topo_order(graph))
      )
      subset <- sample(ids, sample(0:length(ids), 1))
      expect_identical(
        ref_outcome(dagri_topo_order(graph, subset = subset)),
        ref_outcome(ref_topo_order(graph, subset = subset))
      )
    }
  })

  it("names only the nodes on a cycle, not those downstream of one", {
    set.seed(406)
    for (i in 1:40) {
      graph <- ref_random_graph(sample(5:30, 1), sample(5:40, 1), acyclic = FALSE, parallel = 0.3)
      expect_identical(
        ref_outcome(dagri_topo_order(graph)),
        ref_outcome(ref_topo_order(graph))
      )
    }
  })
})

describe("state derivation and planning match the original loops", {
  graphs <- c(ref_graph_batch(505, acyclic = TRUE), ref_graph_batch(506))

  it("dagri_recompute_state() derives the same states, or the same cycle error", {
    for (graph in graphs) {
      expect_identical(
        ref_outcome(dagri_recompute_state(graph)),
        ref_outcome(ref_recompute_state(graph))
      )
    }
  })

  it("dagri_plan() returns the same plan for random targets and holds", {
    set.seed(507)
    for (graph in graphs) {
      ids <- names(graph$nodes)
      targets <- if (stats::runif(1) < 0.3) NULL else sample(ids, sample(seq_along(ids), 1))
      held <- sample(ids, sample(0:min(3, length(ids)), 1))
      holds <- stats::setNames(as.list(sprintf("hold_%s", held)), held)
      expect_identical(
        ref_outcome(dagri_plan(graph, targets = targets, external_holds = holds)),
        ref_outcome(ref_plan(graph, targets = targets, external_holds = holds))
      )
    }
  })

  it("dagri_terminal() and the target closure match on DAGs and cyclic graphs", {
    set.seed(508)
    for (graph in graphs) {
      ids <- names(graph$nodes)
      targets <- sample(ids, sample(seq_along(ids), 1), replace = TRUE)
      expect_identical(dagri_terminal(graph), ref_terminal(graph))
      expect_identical(dagri_terminal(graph, targets), ref_terminal(graph, targets))
      expect_identical(
        dagri_target_closure(graph, targets),
        ref_target_closure(graph, targets)
      )
      expect_identical(
        dagri_pending_gates(graph, targets),
        ref_pending_gates(graph, ref_target_closure(graph, targets))
      )
    }
  })
})

describe("dagri_mermaid() renders what the original renderer rendered", {
  it("matches with default and custom callbacks, with and without resolved gates", {
    set.seed(606)
    label_cb <- function(node) if (node$id == "v2") NULL else paste0("<", node$id, ">")
    class_cb <- function(node) if (nchar(node$id) %% 2 == 0) "even" else NA_character_
    gate_cb <- function(gate, edge) {
      if (gate$id == "q1") NA else sprintf("%s on %s->%s", gate$id, edge$from, edge$to)
    }
    for (graph in ref_graph_batch(607)) {
      for (resolved in c(FALSE, TRUE)) {
        expect_identical(
          dagri_mermaid(graph, include_resolved_gates = resolved),
          ref_mermaid(graph, include_resolved_gates = resolved)
        )
        expect_identical(
          dagri_mermaid(
            graph,
            node_label = label_cb,
            node_class = class_cb,
            gate_label = gate_cb,
            include_resolved_gates = resolved,
            direction = "LR",
            class_defs = "classDef even fill:#eee",
            header = "%%{init: {}}%%"
          ),
          ref_mermaid(
            graph,
            node_label = label_cb,
            node_class = class_cb,
            gate_label = gate_cb,
            include_resolved_gates = resolved,
            direction = "LR",
            class_defs = "classDef even fill:#eee",
            header = "%%{init: {}}%%"
          )
        )
      }
    }
  })

  it("keeps a gate on every edge that shares its edge id", {
    graph <- ref_random_graph(4, 3, parallel = 0)
    graph$edges <- c(graph$edges, graph$edges[1])
    graph$gates <- list(q1 = list(id = "q1", edge_id = names(graph$edges)[[1]], status = "pending"))
    expect_identical(dagri_mermaid(graph), ref_mermaid(graph))
  })
})

describe("dagri_graph_diff() matches the original diff", {
  it("reports the same changes and values on random edits", {
    set.seed(707)
    for (graph in ref_graph_batch(708)) {
      after <- graph
      ids <- names(graph$nodes)
      for (id in sample(ids, sample(0:length(ids), 1))) {
        after$nodes[[id]]$label <- paste("changed", id)
      }
      for (eid in sample(names(graph$edges), sample(0:length(graph$edges), 1))) {
        after$edges[[eid]]$type <- "control"
      }
      for (gid in sample(names(graph$gates), sample(0:length(graph$gates), 1))) {
        after$gates[[gid]]$status <- "resolved"
        after$gates[[gid]]$metadata <- list(touched = TRUE)
      }
      if (length(ids) > 1) {
        after$nodes[[ids[[1]]]] <- NULL
        after$edges <- Filter(function(e) e$from != ids[[1]] && e$to != ids[[1]], after$edges)
        after$gates <- Filter(function(q) q$edge_id %in% names(after$edges), after$gates)
      }
      after$nodes[["fresh"]] <- graph$nodes[[1]]
      if (stats::runif(1) < 0.3) {
        after$edges <- unname(after$edges)
      }
      for (values in c(FALSE, TRUE)) {
        expect_identical(
          ref_outcome(dagri_graph_diff(graph, after, include_values = values)),
          ref_outcome(ref_graph_diff(graph, after, include_values = values))
        )
        expect_identical(
          ref_outcome(dagri_graph_diff(after, graph, include_values = values)),
          ref_outcome(ref_graph_diff(after, graph, include_values = values))
        )
      }
    }
  })

  it("preserves `[[` lookup semantics for empty and NA node keys", {
    for (bad_key in c("", NA_character_)) {
      before <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
        dagri_add_node("a", "k", label = "old")
      names(before$nodes) <- bad_key
      after <- before
      after$nodes[[1]]$label <- "new"
      for (values in c(FALSE, TRUE)) {
        expect_identical(
          ref_outcome(dagri_graph_diff(before, after, include_values = values)),
          ref_outcome(ref_graph_diff(before, after, include_values = values))
        )
        expect_identical(
          dagri_graph_diff(before, after, include_values = values)$changed_nodes,
          character(0)
        )
      }
    }
  })
})

describe("public functions refuse damaged graphs as they did before", {
  it("raises the same condition, or returns the same value", {
    set.seed(808)
    for (trial in seq_len(150)) {
      n <- sample(c(2:6, 20), 1)
      graph <- ref_random_graph(n, m = sample.int(2 * n, 1), decorate = 0.3)
      graph <- ref_damage_graph(graph, setdiff(ref_damage_kinds, ref_declared_damage))
      id <- names(graph$nodes)[[1]]
      info <- paste("trial", trial)
      expect_identical(
        ref_outcome(dagri_topo_order(graph)),
        ref_outcome(ref_topo_order(graph)),
        info = info
      )
      expect_identical(
        ref_outcome(dagri_plan(graph, targets = id)),
        ref_outcome(ref_plan(graph, targets = id)),
        info = info
      )
      expect_identical(
        ref_outcome(dagri_terminal(graph)),
        ref_outcome(ref_terminal(graph)),
        info = info
      )
      expect_identical(
        ref_outcome(dagri_mermaid(graph)),
        ref_outcome(ref_mermaid(graph)),
        info = info
      )
      expect_identical(
        ref_outcome(dagri_graph_diff(graph, graph)),
        ref_outcome(ref_graph_diff(graph, graph)),
        info = info
      )
    }
  })
})

describe("dagri_remove_node() removes what the original removed", {
  it("drops the same edges and gates, in the same order, on random graphs", {
    set.seed(1001)
    for (graph in ref_graph_batch(1002)) {
      for (id in sample(names(graph$nodes), min(3, length(graph$nodes)))) {
        expect_identical(
          ref_outcome(dagri_remove_node(graph, id)),
          ref_outcome(ref_remove_node(graph, id))
        )
      }
    }
  })

  it("removes a hub with a gate on every edge", {
    hub <- ref_random_graph(2, 0)
    for (k in 1:300) {
      eid <- sprintf("x%d", k)
      hub$edges[[eid]] <- list(id = eid, from = "v1", to = "v2", type = "data", metadata = list())
      hub$gates[[sprintf("q%d", k)]] <- list(
        id = sprintf("q%d", k),
        edge_id = eid,
        status = "pending",
        metadata = list()
      )
    }
    hub$gates[["other"]] <- list(id = "other", edge_id = "x7", status = "resolved")
    expect_identical(dagri_remove_node(hub, "v1"), ref_remove_node(hub, "v1"))
    expect_length(dagri_remove_node(hub, "v1")$gates, 0)
  })
})

describe("declared differences on graphs the validator should refuse", {
  # Both shapes pass dagri_validate_graph(); refusing them there is a later
  # change. The base indexed them by name and failed later, or not at all.
  it("refuses an edge endpoint vector of two or more ids when indexing", {
    graph <- ref_random_graph(3, 2, parallel = 0)
    graph$edges[[1]]$from <- c(graph$edges[[1]]$from, "v1")
    expect_silent(dagri_validate_graph(graph))
    expect_error(dagri_topo_order(graph), "values must be length 1")
  })

  it("coerces numeric edge endpoints to character rather than indexing nodes by position", {
    graph <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("2", "k") |>
      dagri_add_node("1", "k") |>
      dagri_add_edge("1", "2", id = "e1")
    graph$edges[["e1"]]$from <- 1L
    expect_silent(dagri_validate_graph(graph))
    expect_identical(dagri_topo_order(graph), c("1", "2"))
    expect_identical(dagri_descendants(graph, "1"), "2")
    expect_identical(dagri_ancestors(graph, "2"), "1")
  })

  it("attaches a factor gate edge_id to the named edge in dagri_mermaid()", {
    graph <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_node("c", "k") |>
      dagri_add_edge("a", "b", id = "e1") |>
      dagri_add_edge("b", "c", id = "e2") |>
      dagri_add_gate("e2", id = "q1")
    graph$gates[["q1"]]$edge_id <- factor("e2")
    out <- dagri_mermaid(graph)
    expect_match(out, 'b -- "gate: q1" --> c', fixed = TRUE)
    expect_no_match(out, 'a -- "gate: q1" --> b', fixed = TRUE)
  })
})

describe("records that are objects take the path that reads fields with `$`", {
  it("refuses an edge whose class makes `$to` name a missing node", {
    registerS3method(
      "$",
      "dagri_test_record",
      function(x, name) if (identical(name, "to")) "ghost" else .subset2(x, name)
    )
    graph <- ref_random_graph(4, 3, parallel = 0, gates = 0)
    graph$edges[[2]] <- structure(graph$edges[[2]], class = "dagri_test_record")
    expect_identical(
      ref_outcome(dagri_validate_graph(graph)),
      ref_outcome(ref_validate_references(graph))
    )
    expect_false(ref_outcome(dagri_validate_graph(graph))$ok)
  })

  it("reads `from` through partial matching as the base did", {
    graph <- ref_random_graph(3, 2, parallel = 0)
    graph$edges[[1]]$fromage <- graph$edges[[1]]$from
    graph$edges[[1]]$from <- NULL
    expect_identical(ref_outcome(dagri_topo_order(graph)), ref_outcome(ref_topo_order(graph)))
    expect_identical(ref_outcome(dagri_plan(graph)), ref_outcome(ref_plan(graph)))
  })

  it("handles partial-match gate `edge_id` in validation, planning, and node removal", {
    g <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge("a", "b", id = "e1") |>
      dagri_add_gate("e1", id = "q1") |>
      dagri_add_gate("e1", id = "q2")
    g$gates[["q1"]]$edge_identifier <- g$gates[["q1"]]$edge_id
    g$gates[["q1"]]$edge_id <- NULL
    expect_identical(
      ref_outcome(dagri_validate_graph(g)),
      ref_outcome(ref_validate_references(g))
    )
    expect_identical(ref_outcome(dagri_plan(g)), ref_outcome(ref_plan(g)))
    expect_identical(
      ref_outcome(dagri_remove_node(g, "a")),
      ref_outcome(ref_remove_node(g, "a"))
    )
  })
})

describe("named and attributed values pass through as they did before", {
  it("keeps the names of pending gate ids in dagri_plan()", {
    g <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge("a", "b", id = "e")
    g <- dagri_add_gate(g, "e", c(reviewer = "approval"))
    expect_identical(dagri_plan(g)$pending_gates, c(reviewer = "approval"))
    expect_identical(
      dagriculture:::dagri_pending_gates(g),
      c(reviewer = "approval")
    )
  })

  it("collects symbol and mixed integer/list gate ids as the base loop did", {
    g <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge("a", "b", id = "e") |>
      dagri_add_gate("e", id = "q1") |>
      dagri_add_gate("e", id = "q2")

    g_sym <- g
    g_sym$gates[["q1"]]$id <- quote(nonexistent_gate_id)
    expect_identical(
      ref_outcome(dagri_plan(g_sym)$pending_gates),
      ref_outcome(ref_plan(g_sym)$pending_gates)
    )
    expect_identical(
      ref_outcome(dagriculture:::dagri_pending_gates(g_sym)),
      ref_outcome(ref_pending_gates(g_sym, names(g_sym$nodes)))
    )

    g_mix <- g
    g_mix$gates[["q1"]]$id <- 7L
    g_mix$gates[["q2"]]$id <- list("q2")
    expect_identical(
      ref_outcome(dagri_plan(g_mix)$pending_gates),
      ref_outcome(ref_plan(g_mix)$pending_gates)
    )
    expect_identical(
      ref_outcome(dagriculture:::dagri_pending_gates(g_mix)),
      ref_outcome(ref_pending_gates(g_mix, names(g_mix$nodes)))
    )
  })

  it("looks a gate's edge up as the original did when its reference is not a string", {
    set.seed(911)
    for (graph in ref_graph_batch(912)) {
      if (length(graph$gates) == 0) {
        next
      }
      q <- sample(seq_along(graph$gates), 1)
      graph$gates[[q]]$edge_id <- factor(graph$gates[[q]]$edge_id)
      # The pending-gate list follows the base exactly. Node states do not:
      # the base's index attached such a gate to the edge at the factor's
      # integer code, and the index now attaches it to the edge it names (a
      # declared difference).
      expect_identical(
        ref_outcome(dagri_plan(graph)$pending_gates),
        ref_outcome(ref_plan(graph)$pending_gates)
      )
      expect_identical(
        ref_outcome(dagriculture:::dagri_pending_gates(graph)),
        ref_outcome(ref_pending_gates(graph, names(graph$nodes)))
      )
    }
  })

  it("treats decorated id arguments as the original implementations did", {
    set.seed(909)
    for (graph in ref_graph_batch(910)) {
      ids <- names(graph$nodes)
      adj <- ref_adjacency(graph)
      start <- ref_decorate(sample(ids, 1), 1)
      expect_identical(
        ref_outcome(dagri_descendants(graph, start)),
        ref_outcome(ref_dfs(start, adj$forward))
      )
      expect_identical(
        ref_outcome(dagri_ancestors(graph, start)),
        ref_outcome(ref_dfs(start, adj$reverse))
      )
      targets <- vapply(sample(ids, sample(seq_along(ids), 1)), ref_decorate, "", p = 0.5)
      expect_identical(
        ref_outcome(dagri_plan(graph, targets = targets)),
        ref_outcome(ref_plan(graph, targets = targets))
      )
      expect_identical(
        ref_outcome(dagri_topo_order(graph, subset = targets)),
        ref_outcome(ref_topo_order(graph, subset = targets))
      )
      expect_identical(
        ref_outcome(dagri_terminal(graph, targets)),
        ref_outcome(ref_terminal(graph, targets))
      )
    }
  })

  it("does not dispatch length() on classed fields during validation screening", {
    local({
      registerS3method(
        "length",
        "dagri_bomb_len",
        function(x) stop("length method should not run"),
        envir = asNamespace("base")
      )
    })
    g <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_node("c", "k") |>
      dagri_add_edge("a", "b", id = "e") |>
      dagri_add_edge("b", "c", id = "f")
    g$edges[["f"]]$to <- structure("c", class = "dagri_bomb_len")
    expect_identical(dagri_validate_graph(g), g)

    g_bad <- g
    g_bad$edges[["e"]]$from <- "ghost"
    expect_error(
      dagri_validate_graph(g_bad),
      class = "dagri_error_invalid_argument"
    )
  })

  it("keeps the underlying string of classed character endpoints in the index", {
    local({
      registerS3method(
        "as.character",
        "dagri_recode_from",
        function(x, ...) "b",
        envir = asNamespace("base")
      )
    })
    g <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge(structure("a", class = "dagri_recode_from"), "b", id = "e")
    expect_identical(dagri_validate_graph(g), g)
    expect_identical(dagri_topo_order(g), c("a", "b"))
  })

  it("preserves warnPartialMatchDollar warnings on partial-match gate fields", {
    g <- dagri_graph(dagri_registry(dagri_kind("k"))) |>
      dagri_add_node("a", "k") |>
      dagri_add_node("b", "k") |>
      dagri_add_edge("a", "b", id = "e") |>
      dagri_add_gate("e", id = "q1")
    names(g$gates[["q1"]])[names(g$gates[["q1"]]) == "edge_id"] <- "edge_identifier"
    old <- options(warnPartialMatchDollar = TRUE, warn = 2)
    on.exit(options(old), add = TRUE)
    expect_error(dagri_validate_graph(g), "partial match")
  })
})
