#' Get a node from a dagriculture graph
#'
#' @param graph A \code{dagri_graph}.
#' @param id Node ID.
#' @export
dagri_node <- function(graph, id) {
  dagri_validate_graph(graph)

  if (!id %in% names(graph$nodes)) {
    abort_dagri("dagri_error_not_found", sprintf("Node %s not found.", id))
  }
  graph$nodes[[id]]
}

#' Get an edge from a dagriculture graph
#'
#' @param graph A \code{dagri_graph}.
#' @param id Edge ID.
#' @export
dagri_edge <- function(graph, id) {
  dagri_validate_graph(graph)

  if (!id %in% names(graph$edges)) {
    abort_dagri("dagri_error_not_found", sprintf("Edge %s not found.", id))
  }
  graph$edges[[id]]
}

#' Get a gate from a dagriculture graph
#'
#' @param graph A \code{dagri_graph}.
#' @param id Gate ID.
#' @export
dagri_gate <- function(graph, id) {
  dagri_validate_graph(graph)

  if (!id %in% names(graph$gates)) {
    abort_dagri("dagri_error_not_found", sprintf("Gate %s not found.", id))
  }
  graph$gates[[id]]
}

#' Get all nodes
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_nodes <- function(graph) {
  dagri_validate_graph(graph)

  graph$nodes
}

#' Get all edges
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_edges <- function(graph) {
  dagri_validate_graph(graph)

  graph$edges
}

#' Get all gates
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_gates <- function(graph) {
  dagri_validate_graph(graph)

  graph$gates
}

#' Get upstream nodes
#'
#' Returns the unique node ids with an edge into `node_id`.
#'
#' @param graph A \code{dagri_graph}.
#' @param node_id Node ID.
#' @export
dagri_upstream <- function(graph, node_id) {
  dagri_validate_graph(graph)
  dagri_validate_single_node(graph, node_id)

  up_edges <- Filter(function(e) e$to == node_id, graph$edges)
  unique(vapply(up_edges, function(e) e$from, character(1)))
}

#' Get downstream nodes
#'
#' Returns the unique node ids with an edge out of `node_id`.
#'
#' @param graph A \code{dagri_graph}.
#' @param node_id Node ID.
#' @export
dagri_downstream <- function(graph, node_id) {
  dagri_validate_graph(graph)
  dagri_validate_single_node(graph, node_id)

  down_edges <- Filter(function(e) e$from == node_id, graph$edges)
  unique(vapply(down_edges, function(e) e$to, character(1)))
}

#' Depth-first traversal over a dagriculture graph
#'
#' Internal helper. Callers must validate the graph and pass a pre-built
#' adjacency `index`. Neighbors are read from `index` instead of scanning the
#' edge list.
#'
#' @param start Starting node ID.
#' @param direction One of `"forward"` (downstream, via `index$forward`) or
#'   `"reverse"` (upstream, via `index$reverse`).
#' @param index Adjacency index from [dagri_adjacency()].
#' @return Character vector of visited node ids (excluding `start`).
#' @keywords internal
dagri_dfs <- function(start, direction = c("forward", "reverse"), index) {
  direction <- match.arg(direction)
  neighbors <- if (direction == "forward") index$forward else index$reverse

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

#' Get all ancestors
#'
#' Returns all node ids reachable from `node_id` by following edges upstream.
#'
#' @param graph A \code{dagri_graph}.
#' @param node_id Node ID.
#' @export
dagri_ancestors <- function(graph, node_id) {
  dagri_validate_graph(graph)
  dagri_validate_single_node(graph, node_id)
  dagri_reach_ids(dagri_index(graph), node_id, "reverse")
}

#' Get all descendants
#'
#' Returns all node ids reachable from `node_id` by following edges downstream.
#'
#' @param graph A \code{dagri_graph}.
#' @param node_id Node ID.
#' @export
dagri_descendants <- function(graph, node_id) {
  dagri_validate_graph(graph)
  dagri_validate_single_node(graph, node_id)
  dagri_reach_ids(dagri_index(graph), node_id, "forward")
}

#' Check path existence
#'
#' @param graph A \code{dagri_graph}.
#' @param from Source Node ID.
#' @param to Target Node ID.
#' @export
dagri_has_path <- function(graph, from, to) {
  dagri_validate_graph(graph)
  dagri_validate_single_node(graph, from)
  dagri_validate_single_node(graph, to)
  dagri_path_exists(dagri_index(graph), from, to)
}

# Node ids reachable from the node `start` (excluding `start` unless it lies on
# a cycle), in breadth-first discovery order.
dagri_reach_ids <- function(index, start, direction = c("forward", "reverse")) {
  direction <- match.arg(direction)
  csr <- if (direction == "forward") index$succ else index$pred
  node_ids <- index$node_ids
  node_ids[dagri_reach(csr, match(start, node_ids), length(node_ids))]
}

# Whether the node `to` is reachable from the node `from` by a path of at least
# one edge. Stops searching as soon as `to` is found.
dagri_path_exists <- function(index, from, to) {
  node_ids <- index$node_ids
  target <- match(to, node_ids)
  reached <- dagri_reach(index$succ, match(from, node_ids), length(node_ids), stop_at = target)
  target %in% reached
}

#' Get graph roots
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_roots <- function(graph) {
  dagri_validate_graph(graph)

  all_nodes <- names(graph$nodes)
  if (length(all_nodes) == 0) {
    return(character(0))
  }
  has_inbound <- unique(vapply(graph$edges, function(e) e$to, character(1)))
  setdiff(all_nodes, has_inbound)
}

#' Get graph leaves
#'
#' @param graph A \code{dagri_graph}.
#' @export
dagri_leaves <- function(graph) {
  dagri_validate_graph(graph)

  all_nodes <- names(graph$nodes)
  if (length(all_nodes) == 0) {
    return(character(0))
  }
  has_outbound <- unique(vapply(graph$edges, function(e) e$from, character(1)))
  setdiff(all_nodes, has_outbound)
}

#' Get topological order
#'
#' @details Cycles are detected here: after the Kahn loop, any node that was not
#'   emitted (i.e. still has non-zero in-degree) lies on a cycle or downstream
#'   of one, and the function aborts with class `dagri_error_cycle`, naming
#'   the nodes that lie on a cycle in `details$cycle_nodes`. [dagri_add_edge()]
#'   prevents cycles at edit time, but consumers (e.g. bayesgrove) deserialize
#'   graphs from JSON, so a corrupted or hand-edited file can smuggle a cycle
#'   past the editing layer; this check ensures a planner never silently drops
#'   cycle-locked nodes from the order.
#'
#' @param graph A \code{dagri_graph}.
#' @param subset Optional subset of nodes.
#' @export
dagri_topo_order <- function(graph, subset = NULL) {
  dagri_validate_graph(graph)
  dagri_topo_order_impl(graph, subset, dagri_index(graph))
}

#' Internal topological-order worker
#'
#' Pure worker shared by [dagri_topo_order()] and the planning/state internals.
#' Callers must validate the graph and build (or pass) the integer `index`.
#'
#' Kahn's algorithm over integer node positions: a node enters the queue when
#' the last of its distinct in-scope predecessors has been emitted, and the
#' queue is first in, first out, so the order is the one the original
#' string-keyed implementation produced.
#'
#' @param graph A \code{dagri_graph}.
#' @param subset Optional subset of nodes; validated via
#'   [dagri_validate_node_ids()] when non-NULL.
#' @param index Integer index from [dagri_index()].
#' @return Character vector of node ids in topological order.
#' @keywords internal
dagri_topo_order_impl <- function(graph, subset = NULL, index) {
  index$node_ids[dagri_topo_positions(graph, subset, index)]
}

# dagri_topo_order_impl() as integer node positions.
dagri_topo_positions <- function(graph, subset = NULL, index) {
  node_ids <- index$node_ids
  nodes_to_consider <- if (is.null(subset)) {
    node_ids
  } else {
    dagri_validate_node_ids(graph, subset, arg = "subset")
  }
  if (length(nodes_to_consider) == 0) {
    return(integer(0))
  }

  n <- length(node_ids)
  scope <- match(nodes_to_consider, node_ids)
  in_scope <- logical(n)
  in_scope[scope] <- TRUE

  # Per node, the number of distinct in-scope nodes with an edge into it.
  # The loop below lowers the count once per such node, so parallel edges
  # count once here.
  ptr <- index$succ$ptr
  items <- index$succ$items
  pair_from <- rep.int(seq_len(n), diff(ptr))
  live <- in_scope[pair_from] & in_scope[items]
  in_degree <- tabulate(items[live], nbins = n)

  queue <- integer(length(scope))
  ready <- scope[in_degree[scope] == 0L]
  tail <- length(ready)
  queue[seq_len(tail)] <- ready
  head <- 1L
  while (head <= tail) {
    u <- queue[[head]]
    head <- head + 1L
    k <- ptr[[u]]
    last <- ptr[[u + 1L]] - 1L
    while (k <= last) {
      v <- items[[k]]
      if (in_scope[[v]]) {
        d <- in_degree[[v]] - 1L
        in_degree[[v]] <- d
        if (d == 0L) {
          tail <- tail + 1L
          queue[[tail]] <- v
        }
      }
      k <- k + 1L
    }
  }

  if (tail < length(scope)) {
    emitted <- logical(n)
    emitted[queue[seq_len(tail)]] <- TRUE
    stuck <- scope[!emitted[scope]]
    cycle_nodes <- node_ids[dagri_nodes_on_cycle(stuck, index)]
    abort_dagri(
      "dagri_error_cycle",
      sprintf(
        "Graph contains a cycle involving nodes: %s.",
        paste(cycle_nodes, collapse = ", ")
      ),
      details = list(cycle_nodes = cycle_nodes)
    )
  }

  queue
}

#' Nodes that lie on a cycle
#'
#' Internal helper for the cycle error in [dagri_topo_order_impl()]. The nodes
#' Kahn's algorithm cannot emit include every in-scope cycle and also the nodes
#' downstream of one, which are on no cycle. A node is on a cycle exactly when
#' it can reach itself; every in-scope cycle lies inside `stuck`, so the search
#' stays inside `stuck`. Runs only when a cycle has already been found.
#'
#' A node reaches itself inside `stuck` exactly when its strongly connected
#' component of the subgraph induced by `stuck` has more than one node, or
#' it has an edge to itself. The components come from one pass of Tarjan's
#' algorithm, written with explicit stacks so deep graphs cannot overflow
#' R's call stack.
#'
#' @param stuck Integer positions of the nodes Kahn's algorithm did not emit.
#' @param index Integer index from [dagri_index()].
#' @return The positions in `stuck` that can reach themselves, in `stuck` order.
#' @keywords internal
dagri_nodes_on_cycle <- function(stuck, index) {
  n <- length(index$node_ids)
  ptr <- index$succ$ptr
  items <- index$succ$items
  in_stuck <- logical(n)
  in_stuck[stuck] <- TRUE

  order_of <- integer(n) # discovery number, 0 while unvisited
  low <- integer(n)
  on_stack <- logical(n)
  on_cycle <- logical(n)
  component <- integer(n) # Tarjan's stack of visited, unassigned nodes
  top <- 0L
  call_node <- integer(n) # the explicit recursion stack
  call_next <- integer(n) # next neighbour slot to look at, per frame
  depth <- 0L
  counter <- 0L

  for (s in stuck) {
    if (order_of[[s]] != 0L) {
      next
    }
    counter <- counter + 1L
    order_of[[s]] <- counter
    low[[s]] <- counter
    top <- top + 1L
    component[[top]] <- s
    on_stack[[s]] <- TRUE
    depth <- 1L
    call_node[[1L]] <- s
    call_next[[1L]] <- ptr[[s]]

    while (depth > 0L) {
      u <- call_node[[depth]]
      k <- call_next[[depth]]
      if (k < ptr[[u + 1L]]) {
        call_next[[depth]] <- k + 1L
        v <- items[[k]]
        if (!in_stuck[[v]]) {
          next
        }
        if (v == u) {
          on_cycle[[u]] <- TRUE
        } else if (order_of[[v]] == 0L) {
          counter <- counter + 1L
          order_of[[v]] <- counter
          low[[v]] <- counter
          top <- top + 1L
          component[[top]] <- v
          on_stack[[v]] <- TRUE
          depth <- depth + 1L
          call_node[[depth]] <- v
          call_next[[depth]] <- ptr[[v]]
        } else if (on_stack[[v]] && order_of[[v]] < low[[u]]) {
          low[[u]] <- order_of[[v]]
        }
        next
      }

      # Every neighbour of `u` is done: close its component if it is a root.
      if (low[[u]] == order_of[[u]]) {
        first <- top
        while (component[[first]] != u) {
          first <- first - 1L
        }
        members <- component[first:top]
        on_stack[members] <- FALSE
        if (length(members) > 1L) {
          on_cycle[members] <- TRUE
        }
        top <- first - 1L
      }
      depth <- depth - 1L
      if (depth > 0L) {
        parent <- call_node[[depth]]
        if (low[[u]] < low[[parent]]) {
          low[[parent]] <- low[[u]]
        }
      }
    }
  }

  stuck[on_cycle[stuck]]
}
