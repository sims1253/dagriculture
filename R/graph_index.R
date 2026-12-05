# Internal adjacency index for traversal and planning.
#
# The index is a derived value: it is built once per public call and never
# stored on the graph, so the pure-value, immutable public API is unchanged.
#
# Internally everything is integer positions: node `i` is `names(graph$nodes)[i]`
# and edge `k` is the k-th entry of `names(graph$edges)`. Neighbour lists are
# stored in compressed sparse row form (one offset vector plus one flat vector
# per direction), so a traversal reads a node's neighbours with two integer
# lookups instead of matching strings against every node or edge name. The
# traversals below are plain loops over preallocated integer vectors, linear in
# the number of nodes plus edges they visit.

# Compressed sparse rows: group the positions `seq_along(key)` by `key`
# (values in 1..n), keeping storage order within each group. Row `i` is
# `items[ptr[i]:(ptr[i + 1] - 1)]`.
dagri_csr <- function(key, n) {
  counts <- tabulate(key, nbins = n)
  list(
    ptr = c(1L, cumsum(counts) + 1L),
    items = order(key, method = "radix")
  )
}

# The edge field `field` of every record as one string, for a graph that
# dagri_validate_graph() accepted. Records the fast path does not take are
# read with `$`, as the validator and the base read them: with partial
# matching and the record's own `$` method, if it has one.
dagri_edge_endpoints <- function(edges, field) {
  dagri_record_strings(edges, field) %||%
    vapply(
      edges,
      function(edge) {
        val <- do.call("$", list(edge, field))
        if (is.character(val)) unclass(val) else as.character(val)
      },
      character(1),
      USE.NAMES = FALSE
    )
}

#' Build the internal integer index of a graph
#'
#' Callers must have validated `graph`. Edges are indexed by their position in
#' `names(graph$edges)` (an edge list without names has no indexed edges) and
#' gates by their position in `names(graph$gates)`; a repeated name refers to
#' its first record, as `[[` does.
#'
#' @param graph A validated `dagri_graph`.
#' @return A list with
#'   - `node_ids`, `edge_ids`, `gate_ids`: character vectors;
#'   - `edge_from`, `edge_to`: node positions of each edge's endpoints;
#'   - `out`, `inc`: edge rows by source and by target node (`dagri_csr()`);
#'   - `succ`, `pred`: neighbour rows, one entry per distinct (from, to) pair
#'     in first-edge order, by source and by target node;
#'   - `pending`: pending gate positions grouped by edge position, in gate
#'     insertion order (`dagri_csr()` rows over edges).
#' @keywords internal
dagri_index <- function(graph) {
  node_ids <- names(graph$nodes) %||% character(0)
  n <- length(node_ids)

  edge_ids <- names(graph$edges) %||% character(0)
  edges <- graph$edges[match(edge_ids, edge_ids)]
  edge_from <- match(dagri_edge_endpoints(edges, "from"), node_ids)
  edge_to <- match(dagri_edge_endpoints(edges, "to"), node_ids)

  # Distinct (from, to) pairs in first-edge order: parallel edges are one
  # neighbour.
  first <- !duplicated((edge_from - 1) * n + edge_to)
  pair_from <- edge_from[first]
  pair_to <- edge_to[first]
  succ <- dagri_csr(pair_from, n)
  succ$items <- pair_to[succ$items]
  pred <- dagri_csr(pair_to, n)
  pred$items <- pair_from[pred$items]

  gate_ids <- names(graph$gates) %||% character(0)
  gates <- graph$gates[match(gate_ids, gate_ids)]
  is_pending <- vapply(gates, function(gate) identical(gate$status, "pending"), logical(1))
  gate_edge <- match(
    vapply(gates, function(gate) as.character(gate$edge_id), character(1), USE.NAMES = FALSE),
    edge_ids
  )
  pending_gates <- which(is_pending)
  pending <- dagri_csr(gate_edge[pending_gates], length(edge_ids))
  pending$items <- pending_gates[pending$items]

  list(
    node_ids = node_ids,
    edge_ids = edge_ids,
    gate_ids = gate_ids,
    edge_from = edge_from,
    edge_to = edge_to,
    out = dagri_csr(edge_from, n),
    inc = dagri_csr(edge_to, n),
    succ = succ,
    pred = pred,
    pending = pending
  )
}

# Row `i` of a CSR structure.
dagri_csr_row <- function(csr, i) {
  from <- csr$ptr[[i]]
  to <- csr$ptr[[i + 1L]] - 1L
  if (to < from) integer(0) else csr$items[from:to]
}

# Concatenated rows `rows` of a CSR structure, in `rows` order.
dagri_csr_rows <- function(csr, rows) {
  if (length(rows) == 0) {
    return(integer(0))
  }
  starts <- csr$ptr[rows]
  lengths <- csr$ptr[rows + 1L] - starts
  csr$items[sequence(lengths, from = starts)]
}

#' Breadth-first reachability over the integer index
#'
#' Visits the nodes reachable from each of `starts` in turn along `csr`
#' (`index$succ` for downstream, `index$pred` for upstream), sharing one
#' visited set. A node is listed when it is first discovered, so each start's
#' nodes appear in breadth-first order, neighbours in first-edge order.
#'
#' With `include_starts = FALSE` a start is not marked as visited before its
#' search, so it is listed only if it is reachable from itself; this is the
#' order [dagri_ancestors()] and [dagri_descendants()] have always returned.
#' With `include_starts = TRUE` each start that is not yet visited is listed
#' before the nodes it reaches, which is the target closure order.
#'
#' @param csr Neighbour rows from [dagri_index()].
#' @param starts Integer node positions.
#' @param n Number of nodes.
#' @param include_starts See Details.
#' @param stop_at Optional node position; the search returns as soon as it is
#'   discovered.
#' @return Integer node positions in visiting order.
#' @keywords internal
dagri_reach <- function(csr, starts, n, include_starts = FALSE, stop_at = 0L) {
  ptr <- csr$ptr
  items <- csr$items
  seen <- logical(n)
  queue <- integer(n)
  head <- 1L
  tail <- 0L
  for (s in starts) {
    if (include_starts) {
      if (seen[[s]]) {
        next
      }
      seen[[s]] <- TRUE
      tail <- tail + 1L
      queue[[tail]] <- s
      u <- 0L
    } else {
      u <- s
    }
    repeat {
      if (u == 0L) {
        if (head > tail) {
          break
        }
        u <- queue[[head]]
        head <- head + 1L
      }
      k <- ptr[[u]]
      last <- ptr[[u + 1L]] - 1L
      while (k <= last) {
        v <- items[[k]]
        if (!seen[[v]]) {
          seen[[v]] <- TRUE
          tail <- tail + 1L
          queue[[tail]] <- v
          if (v == stop_at) {
            return(queue[seq_len(tail)])
          }
        }
        k <- k + 1L
      }
      u <- 0L
    }
  }
  queue[seq_len(tail)]
}

#' Build the internal adjacency maps for a graph
#'
#' Validates `graph` and returns its index as five named lists keyed by id,
#' each entry initialised to `character(0)`:
#'
#' - `forward`: node -> unique vector of downstream neighbor ids
#'   (`edge$from -> edge$to`), keyed by every node id
#' - `reverse`: node -> unique vector of upstream neighbor ids
#'   (`edge$to -> edge$from`), keyed by every node id
#' - `forward_edges`: node -> vector of outgoing edge ids (not uniqued;
#'   each edge is distinct), keyed by every node id
#' - `reverse_edges`: node -> vector of incoming edge ids (not uniqued),
#'   keyed by every node id
#' - `pending_gate_ids_by_edge`: edge -> vector of pending gate ids on that
#'   edge in gate insertion order, keyed by every edge id
#'
#' This is a readable view of [dagri_index()], which the traversals use
#' directly.
#'
#' @param graph A `dagri_graph`.
#' @return A named list with components `forward`, `reverse`,
#'   `forward_edges`, `reverse_edges` (each a named list keyed by node id),
#'   and `pending_gate_ids_by_edge` (a named list keyed by edge id).
#' @keywords internal
dagri_adjacency <- function(graph) {
  dagri_validate_graph(graph)
  index <- dagri_index(graph)

  rows <- function(csr, ids, keys) {
    out <- lapply(seq_along(keys), function(i) ids[dagri_csr_row(csr, i)])
    stats::setNames(out, keys)
  }
  node_ids <- index$node_ids
  list(
    forward = rows(index$succ, node_ids, node_ids),
    reverse = rows(index$pred, node_ids, node_ids),
    forward_edges = rows(index$out, index$edge_ids, node_ids),
    reverse_edges = rows(index$inc, index$edge_ids, node_ids),
    pending_gate_ids_by_edge = rows(index$pending, index$gate_ids, index$edge_ids)
  )
}
