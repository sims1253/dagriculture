#' Abort with a typed dagriculture error
#'
#' @param class Error class.
#' @param message Error message.
#' @param details Optional details list.
#' @keywords internal
abort_dagri <- function(class, message, details = list()) {
  rlang::abort(message, class = class, details = details)
}

#' Validate a dagriculture graph object
#'
#' Ensures the graph has all required top-level fields, validates component types
#' for \code{registry}, \code{nodes}, \code{edges}, and \code{gates}, checks
#' that \code{version} is a single integer, and enforces referential integrity:
#' every edge's \code{$from}/\code{$to} must reference a node in \code{graph$nodes},
#' and every gate's \code{$edge_id} must reference an edge in \code{graph$edges}.
#' An edge whose \code{$from} equals its \code{$to} (a self-loop) aborts with
#' class \code{dagri_error_cycle}.
#'
#' This is the load-time / entry-point validator: it guards every public
#' boundary, so it is kept to structural checks of each record. It does NOT
#' detect cycles longer than a self-loop, because that needs a traversal of
#' the graph and is only needed for topological operations;
#' [dagri_topo_order()] performs that check explicitly.
#'
#' @param graph A \code{dagri_graph}.
#' @return The graph, invisibly, if valid.
#' @keywords internal
dagri_validate_graph <- function(graph) {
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

  # Referential integrity (edge -> node, gate -> edge). The editing API
  # prevents dangling references, but graphs deserialized from JSON bypass
  # it, so this guards the same threat model as the cycle check in
  # dagri_topo_order(). Every public call runs this, so the common case is
  # checked in one vectorised pass. When that pass fails, a second
  # vectorised pass marks the records that could fail the per-record checks,
  # and only those go through them, in storage order: every other record is
  # one the per-record checks accept, so the first record they refuse is the
  # first offending record, and the error is the one the per-record loop
  # over all records would raise.
  node_ids <- names(graph$nodes)
  if (!dagri_edges_look_valid(graph$edges, node_ids)) {
    dagri_validate_edge_records(graph$edges[dagri_suspect_edges(graph$edges, node_ids)], node_ids)
  }
  edge_ids <- names(graph$edges)
  if (!dagri_gates_look_valid(graph$gates, edge_ids)) {
    suspect <- dagri_suspect_records(graph$gates, "edge_id", edge_ids)$suspect
    dagri_validate_gate_records(graph$gates[suspect], edge_ids)
  }

  invisible(graph)
}

# TRUE when a character vector contains any "bytes"-encoded entry (which makes
# vectorised match() / == throw when mixed with UTF-8 strings).
dagri_has_bytes_encoding <- function(x) {
  is.character(x) && any(Encoding(x) == "bytes")
}

# Pull one field from every record as a plain character vector, or NULL when
# any record lacks it or holds anything other than a plain unclassed non-NA,
# non-"bytes" scalar string. `.subset2()` matches the field name exactly and
# skips method dispatch; a record that only has the field under a longer name
# (which `$` would partially match), that is an object (whose class may define
# its own `$`), or whose field is classed or "bytes"-encoded yields NULL here,
# so the caller falls back to code that handles it as the base did.
dagri_record_strings <- function(records, field) {
  if (length(records) == 0L) {
    return(character(0))
  }
  if (
    !all(vapply(records, is.list, logical(1), USE.NAMES = FALSE)) ||
      any(vapply(records, is.object, logical(1), USE.NAMES = FALSE))
  ) {
    return(NULL)
  }
  got <- lapply(records, .subset2, field)
  if (
    any(vapply(got, is.object, logical(1), USE.NAMES = FALSE)) ||
      !all(vapply(got, is.character, logical(1), USE.NAMES = FALSE)) ||
      !all(lengths(got, use.names = FALSE) == 1L)
  ) {
    return(NULL)
  }
  out <- unlist(got, use.names = FALSE)
  if (anyNA(out) || any(Encoding(out) == "bytes")) {
    return(NULL)
  }
  out
}

# TRUE when every edge is a list with plain single-string `from`/`to` that
# name existing nodes and differ from each other, and `node_ids` contains no
# "bytes"-encoded strings. FALSE means "look closer", not "invalid":
# dagri_validate_edge_records() makes the decision then.
dagri_edges_look_valid <- function(edges, node_ids) {
  if (length(edges) == 0) {
    return(TRUE)
  }
  if (dagri_has_bytes_encoding(node_ids)) {
    return(FALSE)
  }
  from <- dagri_record_strings(edges, "from")
  to <- dagri_record_strings(edges, "to")
  if (is.null(from) || is.null(to)) {
    return(FALSE)
  }
  !anyNA(match(from, node_ids)) && !anyNA(match(to, node_ids)) && !any(from == to)
}

# TRUE when every gate is a list with a plain single-string `edge_id` naming
# an existing edge, and `edge_ids` contains no "bytes"-encoded strings. FALSE
# hands over to dagri_validate_gate_records().
dagri_gates_look_valid <- function(gates, edge_ids) {
  if (length(gates) == 0) {
    return(TRUE)
  }
  if (dagri_has_bytes_encoding(edge_ids)) {
    return(FALSE)
  }
  gate_edges <- dagri_record_strings(gates, "edge_id")
  !is.null(gate_edges) && !anyNA(match(gate_edges, edge_ids))
}

# Extract `field` from every plain list record (exact `.subset2()` first, then
# base partial-matching `[[, exact = FALSE` where exact lookup yields NULL).
# Returns `values` (character vector, NA where a record is not a plain list or
# its extracted value is not a plain unclassed non-NA, non-"bytes" scalar
# string) and `plain` (logical vector marking verified plain-string entries).
# Linear in length(records).
dagri_extract_plain_strings <- function(records, field) {
  n <- length(records)
  values <- rep(NA_character_, n)
  plain <- logical(n)
  if (n == 0L) {
    return(list(values = values, plain = plain))
  }
  lists <- which(
    vapply(records, is.list, logical(1), USE.NAMES = FALSE) &
      !vapply(records, is.object, logical(1), USE.NAMES = FALSE)
  )
  if (length(lists) == 0L) {
    return(list(values = values, plain = plain))
  }
  got <- lapply(records[lists], .subset2, field)
  missing <- vapply(got, is.null, logical(1), USE.NAMES = FALSE)
  if (any(missing) && !isTRUE(getOption("warnPartialMatchDollar"))) {
    got[missing] <- lapply(records[lists[missing]], `[[`, field, exact = FALSE)
  }
  plain_char <- !vapply(got, is.object, logical(1), USE.NAMES = FALSE) &
    vapply(got, is.character, logical(1), USE.NAMES = FALSE)
  if (any(plain_char)) {
    cand_idx <- which(plain_char)
    single <- lengths(got[cand_idx], use.names = FALSE) == 1L
    if (any(single)) {
      hit_idx <- cand_idx[single]
      vals <- unlist(got[hit_idx], use.names = FALSE)
      ok <- !is.na(vals) & Encoding(vals) != "bytes"
      if (any(ok)) {
        hit <- lists[hit_idx[ok]]
        values[hit] <- vals[ok]
        plain[hit] <- TRUE
      }
    }
  }
  list(values = values, plain = plain)
}

# Which records the fast check cannot vouch for: anything but a plain list
# (not an object) whose `fields` are plain unclassed non-NA, non-"bytes"
# single strings found in `keys` (when `keys` itself has no "bytes"-encoded
# entries). Returns the logical `suspect` vector and the field values (NA
# where a value is not a verified plain string). Linear in the number of
# records, including when fields are resolved by partial matching.
dagri_suspect_records <- function(records, fields, keys) {
  n <- length(records)
  if (dagri_has_bytes_encoding(keys)) {
    return(list(
      suspect = rep(TRUE, n),
      values = lapply(fields, function(field) rep(NA_character_, n))
    ))
  }
  suspect <- logical(n)
  values <- lapply(fields, function(field) {
    dagri_extract_plain_strings(records, field)$values
  })
  for (value in values) {
    suspect <- suspect | is.na(value) | is.na(match(value, keys))
  }
  list(suspect = suspect, values = values)
}

# Edges the fast check cannot vouch for, as dagri_suspect_records(), plus
# self-loops.
dagri_suspect_edges <- function(edges, node_ids) {
  check <- dagri_suspect_records(edges, c("from", "to"), node_ids)
  same <- check$values[[1]] == check$values[[2]]
  check$suspect | (!is.na(same) & same)
}

# Per-edge structural checks, in storage order, so the first offending edge
# is the one reported.
dagri_validate_edge_records <- function(edges, node_ids) {
  for (e in edges) {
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
    dagri_validate_not_self_loop(e)
  }
  invisible(edges)
}

# Per-gate structural checks, in storage order.
dagri_validate_gate_records <- function(gates, edge_ids) {
  for (g in gates) {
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
  invisible(gates)
}

#' Refuse an edge from a node to itself
#'
#' A self-loop is a cycle on its own. In an acyclic graph no node reaches
#' itself, so the path search in [dagri_add_edge()] finds nothing for an edge
#' from a node to itself. [dagri_add_edge()] calls this before it stores an edge, and
#' [dagri_validate_graph()] calls it for every stored edge, which covers graphs
#' that were loaded or assembled without the editing API.
#'
#' @param edge An edge record with `from`, `to`, and `id`.
#' @return `edge`, invisibly, if it joins two different nodes.
#' @keywords internal
dagri_validate_not_self_loop <- function(edge) {
  # Compare the ids by value: c(src = "a") and matrix("a") are the node "a".
  if (identical(as.vector(edge$from), as.vector(edge$to))) {
    abort_dagri(
      "dagri_error_cycle",
      sprintf(
        "Edge `%s` is a self-loop on node %s; an edge must join two different nodes.",
        edge$id %||% "<unnamed>",
        edge$from
      ),
      details = list(edge_id = edge$id %||% NA, cycle_nodes = edge$from)
    )
  }
  invisible(edge)
}

#' Validate caller-owned metadata
#'
#' Metadata is opaque caller-owned extension data carried on every record type
#' (kind, registry, graph, node, edge, gate). To stay compatible with the
#' persistence contract it must be named plain data: a named list (possibly
#' empty) whose values contain no executable or reference-bearing objects.
#' Nested lists (objects and arrays) are allowed at any depth; closures,
#' environments, formulas, language objects, S4 objects, external pointers,
#' and weak references are rejected recursively.
#'
#' @param x The metadata value to validate.
#' @param arg Argument name used in error messages.
#' @return `x`, invisibly, if valid.
#' @keywords internal
dagri_validate_metadata <- function(x, arg = "metadata") {
  if (!is.list(x) || inherits(x, "data.frame")) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        "`%s` must be a named list, got %s.",
        arg,
        paste(class(x), collapse = "/")
      ),
      details = list(arg = arg, reason = "not_a_list")
    )
  }
  x_names <- names(x)
  if (length(x) > 0L && (is.null(x_names) || anyNA(x_names) || any(x_names == ""))) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf("`%s` must be a named list (all entries must be named).", arg),
      details = list(arg = arg, reason = "unnamed_entries")
    )
  }
  if (dagri_has_reference_value(x)) {
    abort_dagri(
      "dagri_error_invalid_argument",
      sprintf(
        paste0(
          "`%s` must be plain data: closures, environments, formulas, and ",
          "other reference-bearing values are not allowed."
        ),
        arg
      ),
      details = list(arg = arg, reason = "reference_bearing_value")
    )
  }
  invisible(x)
}
