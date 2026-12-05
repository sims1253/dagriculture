# Benchmark every exported dagriculture operation on generated graphs.
#
# Usage (from the package root):
#
#   R_LIBS=<lib with bench> Rscript design/benchmarks/bench.R \
#     --lib=<library holding an installed dagriculture> [--out=bench.csv] \
#     [--sizes=100,1000,10000,100000] \
#     [--shapes=chain,fan,layered,dense,parallel] [--ops=<regex>] \
#     [--budget=5] [--loop-sizes=100,300,1000,3000]
#
# The script loads dagriculture from the library at --lib, so the same
# script can time two installed checkouts (for example origin/master and a
# working branch, each `R CMD INSTALL`ed into its own library) side by side.
# It times installed, byte-compiled code on purpose: pkgload::load_all()
# skips byte compilation and inflates every constant. It needs `bench`.
#
# Graphs are generated directly as graph values, not through the editing
# API, so that building a 100 000-node input does not itself depend on the
# speed of the code under test. Each shape is described in `make_shape()`.
#
# For each operation the script stops at the first size whose median time
# exceeds --budget seconds and records the larger sizes as "skipped". A call
# slower than the budget is timed once and its allocations are not measured;
# a call slower than six budgets is interrupted and recorded as "timeout".
# The edit-loop benchmark ("build_by_edits") builds a chain by repeated
# dagri_add_node() and dagri_add_edge() calls, the pattern most users write.
#
# Output: one CSV row per (shape, V, op) with the median time in seconds,
# the memory allocated by one call in bytes, the iteration count and a
# status. design/benchmarks/report.R turns one or two CSVs into the growth
# table.

suppressPackageStartupMessages({
  library(bench)
})

args <- commandArgs(trailingOnly = TRUE)
arg_value <- function(name, default) {
  hit <- grep(paste0("^--", name, "="), args, value = TRUE)
  if (length(hit) == 0) default else sub(paste0("^--", name, "="), "", hit[[1]])
}

lib_path <- arg_value("lib", NA_character_)
out_path <- arg_value("out", "bench.csv")
sizes <- as.integer(strsplit(arg_value("sizes", "100,1000,10000,100000"), ",")[[1]])
shapes <- strsplit(
  arg_value("shapes", "chain,fan,layered,dense,parallel,gated,gated_fan"),
  ","
)[[1]]
op_filter <- arg_value("ops", ".")
budget <- as.numeric(arg_value("budget", "5"))
loop_sizes <- as.integer(strsplit(arg_value("loop-sizes", "100,300,1000,3000"), ",")[[1]])

if (is.na(lib_path)) {
  stop("--lib=<library with dagriculture installed> is required")
}
library(dagriculture, lib.loc = lib_path)
cat("dagriculture from", find.package("dagriculture"), "\n")
ns <- asNamespace("dagriculture")

# --- Graph generators -------------------------------------------------------

node_record <- function(id) {
  list(
    id = id,
    kind = "node",
    label = NULL,
    params = list(),
    state = "new",
    block_reason = "none",
    metadata = list()
  )
}

# Assemble a graph value from integer edge endpoints. Edge ids are "e<k>";
# when `parallel` > 1 each (from, to) pair appears that many times with
# distinct ids. Every `gate_every`-th edge gets a gate (every tenth by
# default); every other gate is resolved.
assemble_graph <- function(n, from, to, gate_every = 10L) {
  ids <- paste0("n", seq_len(n))
  nodes <- lapply(ids, node_record)
  names(nodes) <- ids

  edge_ids <- paste0("e", seq_along(from))
  edges <- Map(
    function(eid, f, t) list(id = eid, from = f, to = t, type = "data", metadata = list()),
    edge_ids,
    ids[from],
    ids[to]
  )
  names(edges) <- edge_ids

  gated <- edge_ids[seq(1, length(edge_ids), by = gate_every)]
  gate_ids <- paste0("g_", gated)
  gates <- Map(
    function(gid, eid, k) {
      list(
        id = gid,
        edge_id = eid,
        status = if (k %% 2 == 0) "resolved" else "pending",
        metadata = list()
      )
    },
    gate_ids,
    gated,
    seq_along(gated)
  )
  names(gates) <- gate_ids
  if (length(gates) == 0) gates <- stats::setNames(list(), character(0))

  structure(
    list(
      registry = dagri_registry(dagri_kind("node")),
      nodes = nodes,
      edges = edges,
      gates = gates,
      version = 0L,
      metadata = list()
    ),
    class = c("dagri_graph", "list")
  )
}

# Shapes, all acyclic:
# - chain: a path through all V nodes                    (E = V - 1)
# - fan: n1 -> every other node                          (E = V - 1)
# - layered: sqrt(V) layers; each node has 3 random parents in the layer
#   above                                                 (E ~ 3V)
# - dense: each node has up to 25 random parents among the earlier nodes
#                                                         (E ~ 25V)
# - parallel: a chain where each consecutive pair is joined by 4 edges with
#   distinct ids                                          (E = 4(V - 1))
# - gated: the parallel chain with a gate on every edge   (G = E = 4(V - 1))
# - gated_fan: the fan with a gate on every edge, so removing the hub
#   removes every edge and every gate                     (G = E = V - 1)
make_shape <- function(shape, n) {
  set.seed(n)
  switch(
    shape,
    chain = assemble_graph(n, seq_len(n - 1), seq_len(n - 1) + 1L),
    fan = assemble_graph(n, rep(1L, n - 1), seq_len(n - 1) + 1L),
    layered = {
      width <- max(1L, as.integer(round(sqrt(n))))
      layer <- (seq_len(n) - 1L) %/% width
      from <- integer(0)
      to <- integer(0)
      for (v in seq_len(n)[layer > 0]) {
        parents <- which(layer == layer[v] - 1L)
        p <- parents[sample.int(length(parents), min(3L, length(parents)))]
        from <- c(from, p)
        to <- c(to, rep(v, length(p)))
      }
      assemble_graph(n, from, to)
    },
    dense = {
      k <- 25L
      to <- rep(seq_len(n)[-1], pmin(k, seq_len(n - 1)))
      from <- unlist(lapply(seq_len(n)[-1], function(v) {
        sample.int(v - 1L, min(k, v - 1L))
      }))
      assemble_graph(n, from, to)
    },
    parallel = assemble_graph(
      n,
      rep(seq_len(n - 1), each = 4),
      rep(seq_len(n - 1) + 1L, each = 4)
    ),
    gated = assemble_graph(
      n,
      rep(seq_len(n - 1), each = 4),
      rep(seq_len(n - 1) + 1L, each = 4),
      gate_every = 1L
    ),
    gated_fan = assemble_graph(n, rep(1L, n - 1), seq_len(n - 1) + 1L, gate_every = 1L),
    stop("unknown shape ", shape)
  )
}

# --- Operations -------------------------------------------------------------

# Each entry takes the prepared context `ctx` and runs one call.
operations <- function() {
  list(
    validate_graph = function(ctx) ns$dagri_validate_graph(ctx$g),
    dagri_node = function(ctx) dagri_node(ctx$g, ctx$mid),
    dagri_edge = function(ctx) dagri_edge(ctx$g, ctx$mid_edge),
    dagri_gate = function(ctx) dagri_gate(ctx$g, ctx$gate),
    dagri_nodes = function(ctx) dagri_nodes(ctx$g),
    dagri_edges = function(ctx) dagri_edges(ctx$g),
    dagri_gates = function(ctx) dagri_gates(ctx$g),
    dagri_upstream = function(ctx) dagri_upstream(ctx$g, ctx$last),
    dagri_downstream = function(ctx) dagri_downstream(ctx$g, ctx$first),
    dagri_incoming_edges = function(ctx) dagri_incoming_edges(ctx$g, ctx$last),
    dagri_outgoing_edges = function(ctx) dagri_outgoing_edges(ctx$g, ctx$first),
    dagri_ancestors = function(ctx) dagri_ancestors(ctx$g, ctx$last),
    dagri_descendants = function(ctx) dagri_descendants(ctx$g, ctx$first),
    dagri_has_path = function(ctx) dagri_has_path(ctx$g, ctx$first, ctx$last),
    dagri_roots = function(ctx) dagri_roots(ctx$g),
    dagri_leaves = function(ctx) dagri_leaves(ctx$g),
    dagri_topo_order = function(ctx) dagri_topo_order(ctx$g),
    dagri_topo_order_subset = function(ctx) dagri_topo_order(ctx$g, subset = ctx$half),
    dagri_topo_order_cycle = function(ctx) {
      tryCatch(dagri_topo_order(ctx$g_cycle), dagri_error_cycle = function(e) NULL)
    },
    dagri_recompute_state = function(ctx) dagri_recompute_state(ctx$g),
    dagri_eligible = function(ctx) dagri_eligible(ctx$g_state),
    dagri_blocked = function(ctx) dagri_blocked(ctx$g_state),
    dagri_terminal = function(ctx) dagri_terminal(ctx$g),
    dagri_terminal_targets = function(ctx) dagri_terminal(ctx$g, targets = ctx$tail),
    dagri_plan = function(ctx) dagri_plan(ctx$g),
    dagri_plan_targets_holds = function(ctx) {
      dagri_plan(ctx$g, targets = ctx$tail, external_holds = ctx$holds)
    },
    dagri_order_edges = function(ctx) dagri_order_edges(ctx$g$edges),
    dagri_edge_ids = function(ctx) dagri_edge_ids(ctx$g$edges),
    dagri_graph_diff = function(ctx) dagri_graph_diff(ctx$g, ctx$g_changed),
    dagri_graph_diff_values = function(ctx) {
      dagri_graph_diff(ctx$g, ctx$g_changed, include_values = TRUE)
    },
    dagri_nodes_df = function(ctx) dagri_nodes_df(ctx$g),
    dagri_edges_df = function(ctx) dagri_edges_df(ctx$g),
    dagri_gates_df = function(ctx) dagri_gates_df(ctx$g),
    dagri_mermaid = function(ctx) dagri_mermaid(ctx$g),
    print_graph = function(ctx) utils::capture.output(print(ctx$g)),
    print_plan = function(ctx) utils::capture.output(print(ctx$plan)),
    dagri_add_node = function(ctx) dagri_add_node(ctx$g, "new_node", "node"),
    dagri_update_node = function(ctx) dagri_update_node(ctx$g, ctx$mid, label = "x"),
    dagri_remove_node = function(ctx) dagri_remove_node(ctx$g, ctx$mid),
    dagri_remove_node_first = function(ctx) dagri_remove_node(ctx$g, ctx$first),
    dagri_add_edge = function(ctx) dagri_add_edge(ctx$g, ctx$first, ctx$last, id = "new_edge"),
    dagri_update_edge = function(ctx) dagri_update_edge(ctx$g, ctx$mid_edge, type = "control"),
    dagri_remove_edge = function(ctx) dagri_remove_edge(ctx$g, ctx$mid_edge),
    dagri_add_gate = function(ctx) dagri_add_gate(ctx$g, ctx$mid_edge, id = "new_gate"),
    dagri_update_gate = function(ctx) dagri_update_gate(ctx$g, ctx$gate, metadata = list(a = 1)),
    dagri_resolve_gate = function(ctx) dagri_resolve_gate(ctx$g, ctx$gate),
    dagri_reopen_gate = function(ctx) dagri_reopen_gate(ctx$g, ctx$gate),
    dagri_remove_gate = function(ctx) dagri_remove_gate(ctx$g, ctx$gate)
  )
}

# Invalid graphs for the validator's error paths: one bad record of each kind
# the validator reports, placed first, in the middle, or last in its list.
# Each operation validates one of them and catches the error.
invalid_kinds <- c(
  "malformed_edge", "missing_from", "dangling_from", "dangling_to", "self_loop",
  "malformed_gate", "dangling_gate"
)
invalid_positions <- c("first", "middle", "last")

damage <- function(g, kind, position) {
  pick <- function(n) switch(position, first = 1L, middle = (n + 1L) %/% 2L, last = n)
  if (kind %in% c("malformed_gate", "dangling_gate")) {
    k <- pick(length(g$gates))
    if (kind == "malformed_gate") {
      g$gates[[k]]$edge_id <- NULL
    } else {
      g$gates[[k]]$edge_id <- "no_such_edge"
    }
    return(g)
  }
  k <- pick(length(g$edges))
  switch(
    kind,
    malformed_edge = g$edges[[k]] <- c(from = "n1", to = "n2"),
    missing_from = g$edges[[k]]$from <- NULL,
    dangling_from = g$edges[[k]]$from <- "no_such_node",
    dangling_to = g$edges[[k]]$to <- "no_such_node",
    self_loop = g$edges[[k]]$to <- g$edges[[k]]$from
  )
  g
}

error_operations <- function() {
  ops <- list()
  for (kind in invalid_kinds) {
    for (position in invalid_positions) {
      local({
        key <- paste(kind, position, sep = "_")
        ops[[paste0("reject_", key)]] <<- function(ctx) {
          tryCatch(ns$dagri_validate_graph(ctx$invalid[[key]]), error = function(e) e)
        }
      })
    }
  }
  ops
}

make_context <- function(g) {
  ids <- names(g$nodes)
  n <- length(ids)
  # Reverse the first stored edge into a copy of the graph. Every shape stores
  # an edge out of the first layer first, so the cycle sits near the top and
  # most nodes downstream of it cannot be ordered.
  g_cycle <- g
  first_edge <- g$edges[[1]]
  g_cycle$edges[["cycle_back"]] <- list(
    id = "cycle_back", from = first_edge$to, to = first_edge$from, type = "data",
    metadata = list()
  )
  g_changed <- g
  for (id in ids[seq(1, n, length.out = min(n, 10))]) {
    g_changed$nodes[[id]]$label <- "changed"
  }
  g_changed$nodes[["extra"]] <- node_record("extra")
  tail <- ids[seq(max(1, n - 9), n)]
  ctx <- list(
    g = g,
    g_cycle = g_cycle,
    g_changed = g_changed,
    first = ids[[1]],
    last = ids[[n]],
    mid = ids[[(n + 1) %/% 2]],
    mid_edge = names(g$edges)[[(length(g$edges) + 1) %/% 2]],
    gate = names(g$gates)[[1]],
    half = ids[seq_len(n %/% 2)],
    tail = tail,
    holds = stats::setNames(list("hold"), ids[[2]])
  )
  ctx$invalid <- list()
  for (kind in invalid_kinds) {
    for (position in invalid_positions) {
      ctx$invalid[[paste(kind, position, sep = "_")]] <- damage(g, kind, position)
    }
  }
  # Stored states for the readers dagri_eligible() and dagri_blocked(), set
  # directly so that preparing the input does not run dagri_recompute_state().
  ctx$g_state <- g
  for (i in seq_len(n)) {
    blocked <- i %% 3 == 0
    ctx$g_state$nodes[[i]]$state <- if (blocked) "blocked" else "ready"
    ctx$g_state$nodes[[i]]$block_reason <- if (blocked) "gate" else "none"
  }
  # A plan-shaped value for print.dagri_plan(), which only reads lengths.
  ctx$plan <- structure(
    list(
      targets = ids, topo_order = ids, eligible = ids, blocked = list(),
      external_blocked = list(), terminal = ctx$last, pending_gates = character(0),
      node_status = stats::setNames(vector("list", n), ids)
    ),
    class = c("dagri_plan", "list")
  )
  ctx
}

# A single call that runs longer than `limit` seconds is interrupted and
# reported as "timeout", so one pathological operation cannot stall a run.
time_once <- function(fn, ctx, limit) {
  setTimeLimit(elapsed = limit, transient = TRUE)
  on.exit(setTimeLimit(elapsed = Inf), add = TRUE)
  t0 <- proc.time()[["elapsed"]]
  fn(ctx)
  proc.time()[["elapsed"]] - t0
}

measure <- function(fn, ctx) {
  # The first call warms up and sizes the iteration count.
  first <- tryCatch(time_once(fn, ctx, limit = 6 * budget), error = function(e) {
    if (grepl("time limit", conditionMessage(e))) NA_real_ else stop(e)
  })
  if (is.na(first)) {
    return(list(time = 6 * budget, timeout = TRUE))
  }
  if (first > budget) {
    # Too slow to repeat: report the single call. Its allocations are not
    # measured, because the memory profiler slows allocation-heavy calls
    # many times over.
    return(list(time = first, iterations = 1L))
  }
  iterations <- if (first > 1) 1L else max(1L, min(50L, as.integer(1 / max(first, 1e-4))))
  m <- bench::mark(fn(ctx), iterations = iterations, check = FALSE, filter_gc = FALSE)
  list(
    time = as.numeric(stats::median(m$time[[1]])),
    mem = as.numeric(m$mem_alloc),
    iterations = iterations
  )
}

# --- Build-by-edits loop ----------------------------------------------------

build_chain_by_edits <- function(n) {
  g <- dagri_graph(dagri_registry(dagri_kind("node")))
  ids <- paste0("n", seq_len(n))
  for (id in ids) {
    g <- dagri_add_node(g, id, "node")
  }
  for (i in seq_len(n - 1)) {
    g <- dagri_add_edge(g, ids[[i]], ids[[i + 1]])
  }
  g
}

# --- Driver -----------------------------------------------------------------

# Rows are appended to the CSV as they are measured, so an interrupted run
# keeps what it finished.
if (file.exists(out_path)) {
  invisible(file.remove(out_path))
}
add_row <- function(shape, n, e, op, res, status) {
  row <- data.frame(
    shape = shape, V = n, E = e, op = op,
    time_s = res$time %||% NA_real_, mem_bytes = res$mem %||% NA_real_,
    iterations = res$iterations %||% NA_integer_, status = status
  )
  utils::write.table(
    row, out_path, sep = ",", row.names = FALSE,
    col.names = !file.exists(out_path), append = file.exists(out_path)
  )
  cat(sprintf(
    "%-9s V=%-7d E=%-8d %-28s %10s %10s %s\n",
    shape, n, e, op,
    if (is.null(res$time)) "-" else format(bench::as_bench_time(res$time)),
    if (is.null(res$mem)) "-" else format(bench::as_bench_bytes(res$mem)),
    status
  ))
  utils::flush.console()
}

ops <- c(operations(), error_operations())
ops <- ops[grepl(op_filter, names(ops))]

for (shape in shapes) {
  over_budget <- character(0)
  for (n in sizes) {
    if (shape == "dense" && n > 10000) {
      next
    }
    g <- make_shape(shape, n)
    ctx <- make_context(g)
    for (op in names(ops)) {
      if (op %in% over_budget) {
        add_row(shape, n, length(g$edges), op, list(), "skipped")
        next
      }
      res <- tryCatch(measure(ops[[op]], ctx), error = function(e) {
        message(op, ": ", conditionMessage(e))
        NULL
      })
      if (is.null(res)) {
        add_row(shape, n, length(g$edges), op, list(), "error")
        next
      }
      if (isTRUE(res$timeout)) {
        add_row(shape, n, length(g$edges), op, list(time = res$time), "timeout")
        over_budget <- c(over_budget, op)
        next
      }
      add_row(shape, n, length(g$edges), op, res, "ok")
      if (res$time > budget) {
        over_budget <- c(over_budget, op)
      }
    }
    rm(g, ctx)
    invisible(gc())
  }
}

if (grepl(op_filter, "build_by_edits")) {
  for (n in loop_sizes) {
    t0 <- proc.time()[["elapsed"]]
    build_chain_by_edits(n)
    elapsed <- proc.time()[["elapsed"]] - t0
    # Allocations only for builds that are quick enough to repeat profiled.
    mem <- if (elapsed <= budget) bench::bench_memory(build_chain_by_edits(n))$mem_alloc
    res <- list(time = elapsed, mem = if (is.null(mem)) NULL else as.numeric(mem), iterations = 1L)
    add_row("chain", n, n - 1, "build_by_edits", res, "ok")
    if (elapsed > budget * 12) break
  }
}

cat("wrote", out_path, "\n")
