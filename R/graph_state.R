#' Recompute graph state
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_recompute_state <- function(graph) {
  dagri_validate_graph(graph)
  dagri_recompute_state_impl(graph, dagri_index(graph))
}

#' Recompute graph state against a pre-built index
#'
#' Pure worker shared by [dagri_recompute_state()] and [dagri_plan()]. Returns a
#' new graph value with `state`/`block_reason` rewritten in topological order:
#' a node is blocked by `"upstream_blocked"` when the source of any incoming
#' edge is not ready, otherwise by `"gate"` when any incoming edge carries a
#' pending gate, and is ready otherwise.
#'
#' @param graph A \code{dagri_graph}.
#' @param index Integer index from [dagri_index()].
#' @return A new \code{dagri_graph} value with derived node states.
#' @keywords internal
dagri_recompute_state_impl <- function(graph, index) {
  topo <- dagri_topo_positions(graph, index = index)

  n <- length(index$node_ids)
  inc_ptr <- index$inc$ptr
  inc_items <- index$inc$items
  edge_from <- index$edge_from
  gated <- logical(n)
  gated[index$edge_to[diff(index$pending$ptr) > 0L]] <- TRUE

  # 1 = ready, 2 = gate, 3 = upstream_blocked
  status <- integer(n)
  for (u in topo) {
    k <- inc_ptr[[u]]
    last <- inc_ptr[[u + 1L]] - 1L
    blocked <- FALSE
    while (k <= last) {
      if (status[[edge_from[[inc_items[[k]]]]]] != 1L) {
        blocked <- TRUE
        break
      }
      k <- k + 1L
    }
    status[[u]] <- if (blocked) {
      3L
    } else if (gated[[u]]) {
      2L
    } else {
      1L
    }
  }

  state <- c("ready", "blocked", "blocked")
  reason <- c("none", "gate", "upstream_blocked")
  nodes <- graph$nodes
  for (u in topo) {
    node <- nodes[[u]]
    node$state <- state[[status[[u]]]]
    node$block_reason <- reason[[status[[u]]]]
    nodes[[u]] <- node
  }
  graph$nodes <- nodes
  graph
}

#' Get eligible nodes
#'
#' Returns IDs of nodes whose stored state is "ready". Reflects the last
#' [dagri_recompute_state()] pass; call it again after structural or gate
#' changes. [dagri_plan()] recomputes state internally and is always current.
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_eligible <- function(graph) {
  dagri_validate_graph(graph)
  dagri_eligible_impl(graph)
}

# Ids of the nodes whose stored state is "ready".
dagri_eligible_impl <- function(graph) {
  if (length(graph$nodes) == 0) {
    return(character(0))
  }
  names(graph$nodes)[vapply(graph$nodes, function(n) n$state == "ready", logical(1))]
}

#' Get blocked nodes
#'
#' Returns a named list of nodes whose stored state is "blocked" mapped to their
#' block reasons. Reflects the last [dagri_recompute_state()] pass; call it again
#' after structural or gate changes. [dagri_plan()] recomputes state internally
#' and is always current.
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_blocked <- function(graph) {
  dagri_validate_graph(graph)
  dagri_blocked_impl(graph)
}

# Blocked nodes mapped to their stored block reasons.
dagri_blocked_impl <- function(graph) {
  blocked_nodes <- Filter(function(n) n$state == "blocked", graph$nodes)
  res <- lapply(blocked_nodes, function(n) n$block_reason)
  if (length(res) == 0) {
    return(stats::setNames(list(), character(0)))
  }
  res
}

#' Get terminal nodes
#'
#' @param graph A \code{dagri_graph}.
#' @param targets Optional target nodes.
#' @export
dagri_terminal <- function(graph, targets = NULL) {
  dagri_validate_graph(graph)

  index <- dagri_index(graph)
  scoped_targets <- dagri_target_closure_impl(graph, targets, index)
  dagri_terminal_impl(scoped_targets, index)
}

#' Terminal nodes within an already-scoped target closure
#'
#' Pure worker shared by [dagri_terminal()] and [dagri_plan()]: a node is
#' terminal when none of its downstream neighbors are inside `scoped_targets`.
#'
#' @param scoped_targets Character vector of node ids (a target closure).
#' @param index Integer index from [dagri_index()].
#' @return Character vector of terminal node ids.
#' @keywords internal
dagri_terminal_impl <- function(scoped_targets, index) {
  if (length(scoped_targets) == 0) {
    return(character(0))
  }

  n <- length(index$node_ids)
  scope <- match(scoped_targets, index$node_ids)
  in_scope <- logical(n)
  in_scope[scope] <- TRUE
  pair_from <- rep.int(seq_len(n), diff(index$succ$ptr))
  has_down <- logical(n)
  has_down[pair_from[in_scope[index$succ$items]]] <- TRUE

  unique(scoped_targets[!has_down[scope]])
}

#' Create an empty named list
#'
#' Utility for initializing empty named list results.
#'
#' @return An empty named list.
#' @keywords internal
dagri_empty_named_list <- function() {
  stats::setNames(list(), character(0))
}

#' Validate node IDs against a graph
#'
#' Checks that node IDs are valid character strings and exist in the graph.
#'
#' @param graph A \code{dagri_graph}.
#' @param node_ids Character vector of node IDs.
#' @param arg Argument name for error messages.
#' @return Unique, validated node IDs.
#' @keywords internal
dagri_validate_node_ids <- function(graph, node_ids, arg = "node_ids") {
  if (!is.character(node_ids)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf("`%s` must be a character vector of node ids.", arg)
    )
  }

  if (length(node_ids) == 0) {
    return(character(0))
  }

  if (anyNA(node_ids) || any(node_ids == "")) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf("`%s` must be a character vector of node ids.", arg)
    )
  }

  unknown_ids <- setdiff(node_ids, names(graph$nodes))
  if (length(unknown_ids) > 0) {
    abort_dagri(
      "dagri_error_not_found",
      sprintf("Missing node(s): %s.", paste(unknown_ids, collapse = ", ")),
      details = list(node_ids = unknown_ids)
    )
  }

  unique(node_ids)
}

#' Get the structural closure of target nodes
#'
#' @param graph A \code{dagri_graph}.
#' @param targets Optional target nodes.
#' @param index Optional pre-built integer index from [dagri_index()].
#' @keywords internal
dagri_target_closure <- function(graph, targets = NULL, index = NULL) {
  dagri_validate_graph(graph)
  dagri_target_closure_impl(graph, targets, index %||% dagri_index(graph))
}

# The target closure against a pre-built integer index: each target that is
# not already included, followed by its not-yet-included ancestors in
# breadth-first order.
dagri_target_closure_impl <- function(graph, targets, index) {
  if (is.null(targets)) {
    return(names(graph$nodes))
  }

  targets <- dagri_validate_node_ids(graph, targets, arg = "targets")
  node_ids <- index$node_ids
  reached <- dagri_reach(
    index$pred,
    match(targets, node_ids),
    length(node_ids),
    include_starts = TRUE
  )
  node_ids[reached]
}

#' Validate external holds
#'
#' Checks that external holds is a valid named list mapping node IDs to
#' single-character reason strings.
#'
#' @param graph A \code{dagri_graph}.
#' @param external_holds Named list mapping node IDs to reason strings.
#' @return Validated external holds list.
#' @keywords internal
dagri_validate_external_holds <- function(graph, external_holds) {
  if (!is.list(external_holds)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      "`external_holds` must be a named list mapping node ids to reason strings."
    )
  }

  if (length(external_holds) == 0) {
    return(dagri_empty_named_list())
  }

  hold_ids <- names(external_holds)
  if (is.null(hold_ids) || anyNA(hold_ids) || any(hold_ids == "")) {
    abort_dagri(
      "dagri_error_invalid_argument",
      "`external_holds` must be a named list mapping node ids to reason strings."
    )
  }

  unknown_ids <- setdiff(hold_ids, names(graph$nodes))
  if (length(unknown_ids) > 0) {
    abort_dagri(
      "dagri_error_not_found",
      sprintf("Missing node(s): %s.", paste(unknown_ids, collapse = ", ")),
      details = list(node_ids = unknown_ids)
    )
  }

  invalid_reason <- !vapply(
    external_holds,
    function(reason) is.character(reason) && length(reason) == 1 && !is.na(reason),
    logical(1)
  )
  if (any(invalid_reason)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      "Each external hold reason must be a single string.",
      details = list(node_ids = hold_ids[invalid_reason])
    )
  }

  external_holds
}

#' Compute external block propagation
#'
#' Propagates external holds through the topological order, marking downstream
#' nodes as blocked by the nearest upstream hold.
#'
#' @param graph A \code{dagri_graph}.
#' @param targets Target node IDs.
#' @param topo_order Topological ordering of nodes.
#' @param external_holds Named list mapping node IDs to hold reasons.
#' @param index Optional pre-built integer index from [dagri_index()].
#' @return Named list of externally blocked nodes and their reasons.
#' @keywords internal
dagri_external_blocked <- function(graph, targets, topo_order, external_holds, index = NULL) {
  if (length(targets) == 0) {
    return(dagri_empty_named_list())
  }

  holds_in_scope <- external_holds[intersect(names(external_holds), targets)]
  if (length(holds_in_scope) == 0) {
    return(dagri_empty_named_list())
  }

  if (is.null(index)) {
    index <- dagri_index(graph)
  }
  node_ids <- index$node_ids
  n <- length(node_ids)
  topo <- match(topo_order, node_ids)
  rank <- integer(n)
  rank[topo] <- seq_along(topo)

  # source[[u]]: the held node whose reason node `u` carries, 0 when none.
  hold_at <- match(names(holds_in_scope), node_ids)
  held <- logical(n)
  held[hold_at] <- TRUE
  source <- integer(n)
  pred_ptr <- index$pred$ptr
  pred_items <- index$pred$items
  for (u in topo) {
    if (held[[u]]) {
      source[[u]] <- u
      next
    }
    # The blocked upstream neighbour that comes first in topological order.
    best <- 0L
    k <- pred_ptr[[u]]
    last <- pred_ptr[[u + 1L]] - 1L
    while (k <= last) {
      p <- pred_items[[k]]
      if (source[[p]] != 0L && (best == 0L || rank[[p]] < rank[[best]])) {
        best <- p
      }
      k <- k + 1L
    }
    if (best != 0L) {
      source[[u]] <- source[[best]]
    }
  }

  blocked <- topo[source[topo] != 0L]
  if (length(blocked) == 0) {
    return(dagri_empty_named_list())
  }
  reasons <- vector("list", n)
  reasons[hold_at] <- holds_in_scope
  stats::setNames(reasons[source[blocked]], node_ids[blocked])
}

#' Get pending gates
#'
#' @param graph A \code{dagri_graph}.
#' @param targets Optional target nodes.
#' @param index Optional pre-built integer index from [dagri_index()].
#' @keywords internal
dagri_pending_gates <- function(graph, targets = NULL, index = NULL) {
  dagri_validate_graph(graph)

  if (is.null(index)) {
    index <- dagri_index(graph)
  }
  scoped_targets <- dagri_target_closure_impl(graph, targets, index)
  dagri_pending_gates_impl(graph, scoped_targets, index)
}

# Ids of the pending gates whose edge points into `scoped_targets`, in gate
# insertion order. The loop is the original one, record for record: the same
# `status != "pending"` test, the same missing-edge error, and `c()` to
# collect the ids, so their names survive. Only the lookups are new. Every
# gate whose `edge_id` resolves to a plain non-empty string (including via
# partial matching on plain lists) is matched against the edge names in one
# vectorised pass and tested against a logical scope vector; only individual
# gates with non-plain references take `graph$edges[[gate$edge_id]]` and `%in%`.
dagri_pending_gates_impl <- function(graph, scoped_targets, index) {
  if (length(scoped_targets) == 0 || length(graph$gates) == 0) {
    return(character(0))
  }

  gates <- graph$gates
  use_fast <- !dagri_has_bytes_encoding(index$edge_ids) &&
    !dagri_has_bytes_encoding(index$node_ids) &&
    !dagri_has_bytes_encoding(scoped_targets)
  gate_edge_ids <- if (use_fast) dagri_record_strings(gates, "edge_id") else NULL
  if (!is.null(gate_edge_ids)) {
    plain <- nzchar(gate_edge_ids)
    edge_at <- match(gate_edge_ids, index$edge_ids)
  } else if (use_fast) {
    extracted <- dagri_extract_plain_strings(gates, "edge_id")
    plain <- extracted$plain & nzchar(extracted$values)
    edge_at <- rep(NA_integer_, length(gates))
    if (any(plain)) {
      edge_at[plain] <- match(extracted$values[plain], index$edge_ids)
    }
  } else {
    plain <- logical(length(gates))
    edge_at <- rep(NA_integer_, length(gates))
  }
  in_scope <- logical(length(index$node_ids))
  if (any(plain)) {
    in_scope[match(scoped_targets, index$node_ids)] <- TRUE
  }

  pending_gates <- vector("list", length(gates))
  k <- 0L
  for (i in seq_along(gates)) {
    gate <- gates[[i]]
    if (gate$status != "pending") {
      next
    }

    if (plain[[i]]) {
      pos <- edge_at[[i]]
      found <- !is.na(pos)
    } else {
      edge <- graph$edges[[gate$edge_id]]
      found <- !is.null(edge)
    }
    if (!found) {
      abort_dagri(
        "dagri_error_not_found",
        sprintf("Missing edge: %s.", gate$edge_id),
        details = list(edge_id = gate$edge_id)
      )
    }

    targeted <- if (plain[[i]]) {
      in_scope[[index$edge_to[[pos]]]]
    } else {
      edge$to %in% scoped_targets
    }
    if (targeted) {
      k <- k + 1L
      pending_gates[k] <- list(gate$id)
    }
  }

  if (k == 0L) {
    return(character(0))
  }
  collected <- pending_gates[seq_len(k)]
  if (all(vapply(collected, function(x) is.character(x) && !is.object(x), logical(1)))) {
    return(do.call(c, c(list(character(0)), collected)))
  }
  out <- character(0)
  for (id in collected) {
    out <- c(out, id)
  }
  out
}

#' Build the per-node status view for a plan
#'
#' Pure worker shared by [dagri_plan()]: assembles the per-node `node_status`
#' map — one entry per node in `topo_order`, each carrying the derived
#' structural state, its block reason, the pending gates on the node's inbound
#' edges, the propagated external hold reason, the direct structurally blocked
#' upstream neighbors, and final structural eligibility.
#'
#' Structural eligibility and external blocking stay separate: `eligible` is
#' `TRUE` whenever the derived state is "ready", even when the node carries an
#' `external_hold` (mirroring the deliberate overlap between `plan$eligible`
#' and `plan$external_blocked`).
#'
#' Deterministic ordering: entries follow `topo_order`; `pending_gates` follows
#' incoming-edge insertion order, then gate insertion order within each edge;
#' `upstream_blockers` follows incoming-edge insertion order and is unique.
#'
#' @param graph A \code{dagri_graph} with derived states from
#'   [dagri_recompute_state_impl()].
#' @param topo_order Character vector of node ids in topological order (the
#'   plan's target closure).
#' @param external_blocked Named list from [dagri_external_blocked()].
#' @param index Integer index from [dagri_index()].
#' @return A named list keyed by node id, in `topo_order` order; each entry is
#'   a named list with `state`, `block_reason`, `pending_gates`,
#'   `external_hold`, `upstream_blockers`, and `eligible`.
#' @keywords internal
dagri_node_status_impl <- function(graph, topo_order, external_blocked, index) {
  if (length(topo_order) == 0) {
    return(dagri_empty_named_list())
  }

  nodes <- graph$nodes
  node_ids <- index$node_ids
  gate_ids <- index$gate_ids
  not_ready <- vapply(nodes, function(node) node$state != "ready", logical(1), USE.NAMES = FALSE)
  positions <- match(topo_order, node_ids)
  hold_at <- match(topo_order, names(external_blocked))

  entries <- lapply(seq_along(topo_order), function(i) {
    u <- positions[[i]]
    node <- nodes[[u]]
    upstream <- dagri_csr_row(index$pred, u)
    list(
      state = node$state,
      block_reason = node$block_reason,
      pending_gates = gate_ids[dagri_csr_rows(index$pending, dagri_csr_row(index$inc, u))],
      external_hold = if (is.na(hold_at[[i]])) NULL else external_blocked[[hold_at[[i]]]],
      upstream_blockers = node_ids[upstream[not_ready[upstream]]],
      eligible = node$state == "ready"
    )
  })
  stats::setNames(entries, topo_order)
}

#' Create a structural plan
#'
#' @details State is derived internally, so the plan is always current
#'   even if the input graph was never passed through
#'   [dagri_recompute_state()]; the input graph value itself is not mutated.
#'
#'   The result carries S3 class `c("dagri_plan", "list")` so
#'   [print.dagri_plan()] dispatches; underneath it remains a plain named list
#'   with the fields documented below. Field access (`plan$targets`, etc.) and
#'   serialization are unchanged.
#'
#' @param graph A \code{dagri_graph}.
#' @param targets Optional target nodes.
#' @param external_holds Optional named list mapping node ids to external hold
#'   reason strings. These affect planning output without mutating graph state.
#' @return A `dagri_plan` (a named list with S3 class
#'   \code{c("dagri_plan", "list")}) with components:
#'   \describe{
#'     \item{\code{targets}}{Character vector of the planned target closure
#'       (the requested targets plus all their ancestors).}
#'     \item{\code{topo_order}}{Character vector of \code{targets} in
#'       topological order.}
#'     \item{\code{eligible}}{Character vector of structurally ready nodes
#'       within \code{targets}. External holds never remove a node from this
#'       set.}
#'     \item{\code{blocked}}{Named list mapping each structurally blocked
#'       target to its derived block reason (\code{"gate"} or
#'       \code{"upstream_blocked"}).}
#'     \item{\code{external_blocked}}{Named list mapping each externally held
#'       target — and every target downstream of it — to the propagated hold
#'       reason. A node can appear here and in \code{eligible} at the same
#'       time: structural eligibility and external blocking are separate.}
#'     \item{\code{terminal}}{Character vector of targets with no downstream
#'       neighbors inside \code{targets}.}
#'     \item{\code{pending_gates}}{Character vector of pending gate ids on
#'       inbound edges of the target closure, in gate insertion order.}
#'     \item{\code{node_status}}{Named list keyed by node id covering exactly
#'       \code{targets}, ordered by \code{topo_order}. Each entry is a named
#'       list with:
#'       \describe{
#'         \item{\code{state}}{Single string: the derived structural state
#'           (\code{"ready"} or \code{"blocked"}) after the internal
#'           recompute.}
#'         \item{\code{block_reason}}{Single string: the structural block
#'           reason (\code{"none"}, \code{"gate"}, or
#'           \code{"upstream_blocked"}).}
#'         \item{\code{pending_gates}}{Character vector of pending gate ids
#'           attached to the node's inbound edges, in deterministic order —
#'           edge insertion order, then gate insertion order within each
#'           edge; \code{character(0)} when none.}
#'         \item{\code{external_hold}}{\code{NULL} when the node is not
#'           externally blocked; otherwise the single-string propagated hold
#'           reason (the same value \code{external_blocked[[id]]} carries).}
#'         \item{\code{upstream_blockers}}{Character vector of direct upstream
#'           neighbor ids (incoming-edge sources) whose derived state is not
#'           \code{"ready"}; unique, in incoming-edge insertion order;
#'           \code{character(0)} when none.}
#'         \item{\code{eligible}}{Single logical: structural eligibility,
#'           identical to membership in the plan's \code{eligible} field.
#'           Deliberately remains \code{TRUE} when the node is externally
#'           held — structural eligibility and external blocking are separate
#'           axes, so an entry can carry \code{eligible = TRUE} together with
#'           a non-\code{NULL} \code{external_hold}.}
#'       }}
#'   }
#' @export
dagri_plan <- function(graph, targets = NULL, external_holds = list()) {
  dagri_validate_graph(graph)

  external_holds <- dagri_validate_external_holds(graph, external_holds)

  # One index serves every step: recomputing state changes node records only.
  index <- dagri_index(graph)
  graph <- dagri_recompute_state_impl(graph, index)
  targets <- dagri_target_closure_impl(graph, targets, index)

  topo <- dagri_topo_order_impl(graph, subset = targets, index = index)

  eligible_nodes <- intersect(targets, dagri_eligible_impl(graph))

  all_blocked <- dagri_blocked_impl(graph)
  blocked_list <- all_blocked[intersect(targets, names(all_blocked))]
  if (length(blocked_list) == 0) {
    blocked_list <- dagri_empty_named_list()
  }

  external_blocked <- dagri_external_blocked(graph, targets, topo, external_holds, index = index)

  structure(
    list(
      targets = targets,
      topo_order = topo,
      eligible = eligible_nodes,
      blocked = blocked_list,
      external_blocked = external_blocked,
      terminal = dagri_terminal_impl(targets, index),
      pending_gates = dagri_pending_gates_impl(graph, targets, index),
      node_status = dagri_node_status_impl(graph, topo, external_blocked, index)
    ),
    class = c("dagri_plan", "list")
  )
}
