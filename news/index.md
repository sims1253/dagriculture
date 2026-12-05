# Changelog

## dagriculture 0.3.0

This release covers all changes since 0.1.6. Version 0.2.0 was never
released; its changes are listed here.

### Performance

- **Graph validation is linear:** the editing functions, the getters and
  queries,
  [`dagri_topo_order()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order.md),
  [`dagri_recompute_state()`](https://sims1253.github.io/dagriculture/reference/dagri_recompute_state.md),
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md),
  [`dagri_terminal()`](https://sims1253.github.io/dagriculture/reference/dagri_terminal.md),
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md),
  [`dagri_graph_diff()`](https://sims1253.github.io/dagriculture/reference/dagri_graph_diff.md)
  and the `dagri_*_df()` accessors check the graph’s references before
  they read it. That check cost time and memory proportional to nodes
  times edges; it is now proportional to nodes plus edges for
  plain-string references (including on invalid graphs and partially
  matched plain-string fields), falling back per record only for
  hand-assembled non-plain-character, classed, or `"bytes"`-encoded
  references.
- **Traversal, ordering and planning are linear:**
  [`dagri_ancestors()`](https://sims1253.github.io/dagriculture/reference/dagri_ancestors.md),
  [`dagri_descendants()`](https://sims1253.github.io/dagriculture/reference/dagri_descendants.md),
  [`dagri_has_path()`](https://sims1253.github.io/dagriculture/reference/dagri_has_path.md),
  the cycle check in
  [`dagri_add_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_add_edge.md),
  [`dagri_topo_order()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order.md)
  and its cycle report,
  [`dagri_recompute_state()`](https://sims1253.github.io/dagriculture/reference/dagri_recompute_state.md),
  [`dagri_terminal()`](https://sims1253.github.io/dagriculture/reference/dagri_terminal.md),
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md),
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md),
  [`dagri_graph_diff()`](https://sims1253.github.io/dagriculture/reference/dagri_graph_diff.md)
  and
  [`dagri_remove_node()`](https://sims1253.github.io/dagriculture/reference/dagri_remove_node.md)
  on a node with many gated edges looked records up by name or grew
  their results one element at a time; they now work on integer
  positions.
  [`dagri_graph_diff()`](https://sims1253.github.io/dagriculture/reference/dagri_graph_diff.md)
  still sorts the edge ids, as
  [`dagri_edge_ids()`](https://sims1253.github.io/dagriculture/reference/dagri_edge_ids.md)
  and
  [`dagri_order_edges()`](https://sims1253.github.io/dagriculture/reference/dagri_order_edges.md)
  do.
- On a 10 000-node chain, measured on a busy machine (before -\> after):
  [`dagri_add_node()`](https://sims1253.github.io/dagriculture/reference/dagri_add_node.md)
  21 s -\> 59 ms,
  [`dagri_topo_order()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order.md)
  \> 30 s -\> 0.14 s,
  [`dagri_ancestors()`](https://sims1253.github.io/dagriculture/reference/dagri_ancestors.md)
  \> 30 s -\> 0.12 s;
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md)
  takes 61 ms on 1 000 nodes (30 s before) and 0.9 s on 10 000.
- Building a graph with one
  [`dagri_add_node()`](https://sims1253.github.io/dagriculture/reference/dagri_add_node.md)
  or
  [`dagri_add_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_add_edge.md)
  call per element still takes time proportional to the graph per call,
  because each call validates the whole graph: a 1 000-node chain builds
  in about 2.4 s instead of about 3 minutes, a 10 000-node chain in
  about 5 minutes.

### Behavior changes

Results and errors are unchanged for well-formed graphs built with the
editing API, apart from the invalid-UTF-8 callback ordering note below.
A graph assembled or loaded by other means can pass
[`dagri_validate_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_graph.md)
while being malformed in ways the validator does not check; for these
the results now differ:

- An edge whose `from` or `to` holds two or more node ids still makes
  the traversal and planning functions fail, but with R’s “values must
  be length 1” error instead of “subscript out of bounds”.
- On a hand-assembled graph where an edge’s `from` or `to` is a numeric
  index (for example `1L`), it is now coerced to character (`"1"`)
  rather than indexing `graph$nodes` by position.
- A gate whose `edge_id` is a factor now attaches to the edge it names
  in both state derivation and
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md)
  rendering; before, both attached it to the edge at the factor’s
  integer code. `plan$pending_gates` is unchanged.
- A node key in one encoding and an equal edge endpoint in another now
  yield the key’s encoding in results; the strings are equal.
- When a node label is invalid UTF-8 and the `node_class` callback of
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md)
  also fails, the callback’s error now comes first; the callbacks run in
  the same order as before.

### Breaking changes

- Minimum R version raised to 4.4.0; `%||%` relies on base R, which
  provides it since 4.4.0.
- [`dagri_ancestors()`](https://sims1253.github.io/dagriculture/reference/dagri_ancestors.md),
  [`dagri_descendants()`](https://sims1253.github.io/dagriculture/reference/dagri_descendants.md),
  [`dagri_upstream()`](https://sims1253.github.io/dagriculture/reference/dagri_upstream.md),
  [`dagri_downstream()`](https://sims1253.github.io/dagriculture/reference/dagri_downstream.md),
  and
  [`dagri_has_path()`](https://sims1253.github.io/dagriculture/reference/dagri_has_path.md)
  now abort with `dagri_error_not_found` for unknown node ids
  (previously they returned silent empties or `FALSE`).
- The id arguments
  (`id`/`node_id`/`from`/`to`/`edge_id`/`gate_id`/`name`) of
  [`dagri_kind()`](https://sims1253.github.io/dagriculture/reference/dagri_kind.md),
  [`dagri_add_node()`](https://sims1253.github.io/dagriculture/reference/dagri_add_node.md),
  [`dagri_update_node()`](https://sims1253.github.io/dagriculture/reference/dagri_update_node.md),
  [`dagri_remove_node()`](https://sims1253.github.io/dagriculture/reference/dagri_remove_node.md),
  [`dagri_add_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_add_edge.md),
  [`dagri_update_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_update_edge.md),
  [`dagri_remove_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_remove_edge.md),
  [`dagri_add_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_add_gate.md),
  [`dagri_update_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_update_gate.md),
  [`dagri_remove_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_remove_gate.md),
  [`dagri_resolve_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_resolve_gate.md),
  [`dagri_reopen_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_reopen_gate.md),
  [`dagri_upstream()`](https://sims1253.github.io/dagriculture/reference/dagri_upstream.md),
  [`dagri_downstream()`](https://sims1253.github.io/dagriculture/reference/dagri_downstream.md),
  [`dagri_ancestors()`](https://sims1253.github.io/dagriculture/reference/dagri_ancestors.md),
  [`dagri_descendants()`](https://sims1253.github.io/dagriculture/reference/dagri_descendants.md),
  [`dagri_has_path()`](https://sims1253.github.io/dagriculture/reference/dagri_has_path.md),
  [`dagri_incoming_edges()`](https://sims1253.github.io/dagriculture/reference/dagri_incoming_edges.md)
  and
  [`dagri_outgoing_edges()`](https://sims1253.github.io/dagriculture/reference/dagri_outgoing_edges.md)
  now reject vectors, `NA`, and empty strings with
  `dagri_error_invalid_argument`. The getters
  [`dagri_node()`](https://sims1253.github.io/dagriculture/reference/dagri_node.md),
  [`dagri_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_edge.md)
  and
  [`dagri_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_gate.md)
  do not check their `id` this way.
- `dagri_add_gate(graph, edge, ...)`’s `edge` parameter has been renamed
  to `edge_id` for consistency with the rest of the API. Update named
  call sites.
- [`abort_dagri()`](https://sims1253.github.io/dagriculture/reference/abort_dagri.md),
  [`dagri_target_closure()`](https://sims1253.github.io/dagriculture/reference/dagri_target_closure.md),
  and
  [`dagri_pending_gates()`](https://sims1253.github.io/dagriculture/reference/dagri_pending_gates.md)
  are no longer exported; their results are reachable through
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md)’s
  `targets` and `pending_gates` fields.

### Behavior changes

- [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md)
  now derives node state internally on a local copy of the graph, so the
  returned `eligible`/`blocked` are always current even when the input
  graph was never passed through
  [`dagri_recompute_state()`](https://sims1253.github.io/dagriculture/reference/dagri_recompute_state.md).
  The input graph value is not mutated.
- `metadata` is now validated at every entry point
  ([`dagri_kind()`](https://sims1253.github.io/dagriculture/reference/dagri_kind.md),
  [`dagri_registry()`](https://sims1253.github.io/dagriculture/reference/dagri_registry.md),
  [`dagri_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_graph.md),
  [`dagri_add_node()`](https://sims1253.github.io/dagriculture/reference/dagri_add_node.md),
  [`dagri_update_node()`](https://sims1253.github.io/dagriculture/reference/dagri_update_node.md),
  [`dagri_add_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_add_edge.md),
  [`dagri_update_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_update_edge.md),
  [`dagri_add_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_add_gate.md),
  [`dagri_update_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_update_gate.md)):
  it must be a named list of plain data, and closures, environments,
  formulas, language objects, S4 objects, external pointers, or weak
  references are rejected with `dagri_error_invalid_argument`
  (previously metadata was stored unvalidated, so code-bearing or
  reference-bearing values could silently enter graphs and later break
  serialization).
- **Cycle detection in
  [`dagri_topo_order()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order.md):**
  Kahn’s algorithm aborts with `dagri_error_cycle`
  (`details$cycle_nodes`) instead of silently returning a partial order;
  closes a hole for graphs deserialized from JSON. `details$cycle_nodes`
  and the message name only the nodes that lie on a cycle, not the nodes
  downstream of one. Two edges between the same pair of nodes are no
  longer reported as a cycle.
- **Referential integrity in
  [`dagri_validate_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_graph.md):**
  dangling edge `from`/`to` or gate `edge_id` references abort with
  `dagri_error_invalid_argument`; guards data loaded from disk.
- **Self-loops are refused:** `dagri_add_edge(graph, "a", "a")` now
  aborts with `dagri_error_cycle` instead of storing an edge from `a` to
  itself. A graph that already holds a self-loop, for example one loaded
  from disk, is refused with the same class by every function that takes
  a graph, except the print methods, with the edge id in
  `details$edge_id` and the node in `details$cycle_nodes`. Before, such
  a graph passed validation: `dagri_has_path(graph, "a", "a")` returned
  `TRUE`,
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md)
  drew the loop, and only the topological functions aborted.

### Features

- **Graph boundary helpers:** added
  [`dagri_incoming_edges()`](https://sims1253.github.io/dagriculture/reference/dagri_incoming_edges.md),
  [`dagri_outgoing_edges()`](https://sims1253.github.io/dagriculture/reference/dagri_outgoing_edges.md),
  [`dagri_order_edges()`](https://sims1253.github.io/dagriculture/reference/dagri_order_edges.md),
  and
  [`dagri_edge_ids()`](https://sims1253.github.io/dagriculture/reference/dagri_edge_ids.md).
- **Mermaid flowchart export:** added
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md)
  — a pure graph-to-text renderer with injectable label/class functions
  and pending-gate annotations.
- **Print methods and S3 classes:**
  [`dagri_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_graph.md)
  and
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md)
  stamp S3 classes (still plain lists underneath) and gain
  [`print.dagri_graph()`](https://sims1253.github.io/dagriculture/reference/print.dagri_graph.md)
  /
  [`print.dagri_plan()`](https://sims1253.github.io/dagriculture/reference/print.dagri_plan.md)
  summaries.
- **Metadata support across constructors:**
  [`dagri_kind()`](https://sims1253.github.io/dagriculture/reference/dagri_kind.md),
  [`dagri_registry()`](https://sims1253.github.io/dagriculture/reference/dagri_registry.md),
  and
  [`dagri_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_graph.md)
  now accept a `metadata` argument (named plain data, stored as given),
  so graph/registry/kind metadata no longer requires mutating package
  internals.
- **Edge and gate update mutators:** added
  [`dagri_update_edge()`](https://sims1253.github.io/dagriculture/reference/dagri_update_edge.md)
  (optional `type`/`metadata` replacement) and
  [`dagri_update_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_update_gate.md)
  (optional `metadata` replacement). Both are immutable
  value-in/value-out mutators using the same replace-not-merge semantics
  as
  [`dagri_update_node()`](https://sims1253.github.io/dagriculture/reference/dagri_update_node.md),
  and both bump `graph$version` by 1.
  [`dagri_graph_diff()`](https://sims1253.github.io/dagriculture/reference/dagri_graph_diff.md)
  reports these metadata and `type` edits through
  `changed_edges`/`changed_gates`.
- **Graph diffing:** added
  [`dagri_graph_diff()`](https://sims1253.github.io/dagriculture/reference/dagri_graph_diff.md),
  a pure diff of two graphs. It reports `added_nodes`, `removed_nodes`,
  `added_edges`, `removed_edges`, `added_gates`, `removed_gates`, and
  `changed_nodes` / `changed_edges` / `changed_gates`. `changed_*`
  covers ids present in both graphs whose tracked fields differ — node
  `kind`/`label`/`params`/`state`/ `block_reason`/`metadata`, edge
  `from`/`to`/`type`/`metadata`, gate `edge_id`/`status`/`metadata` —
  compared with [`identical()`](https://rdrr.io/r/base/identical.html)
  on in-memory values; `graph$version` is ignored. The new
  `include_values = TRUE` adds a `values` element carrying
  `list(before = ..., after = ...)` per changed field. `changed_*` ids
  are ordered by the named-map insertion order of `after`.
- **Tabular accessors:** added
  [`dagri_nodes_df()`](https://sims1253.github.io/dagriculture/reference/dagri_nodes_df.md),
  [`dagri_edges_df()`](https://sims1253.github.io/dagriculture/reference/dagri_edges_df.md),
  and
  [`dagri_gates_df()`](https://sims1253.github.io/dagriculture/reference/dagri_gates_df.md)
  — base `data.frame` views of the stored node, edge, and gate records
  for reporting consumers. Rows follow graph insertion order,
  `params`/`metadata` stay list-columns holding the stored lists
  verbatim, ids live in the `id` column instead of row names, and empty
  graphs yield zero-row frames with identical column names and classes.
- **Customization hooks for
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md):**
  the renderer gains `gate_label`, `include_resolved_gates`,
  `class_defs`, and `header` arguments without changing its pure
  graph-to-text contract. With every argument at its default the output
  is byte-for-byte identical to before.
- **`gate_label` callback:** `function(gate, edge) -> string` supplies
  per-gate edge annotation labels (e.g. “pending review”, reviewer
  names) instead of the default `gate: <id>` text; `NULL`/`NA` returns
  fall back to the default, and non-character or multi-element returns
  are coerced exactly like `node_label` returns.
- **`include_resolved_gates`:** opt-in flag that also annotates resolved
  gates on their edge, each suffixed with `" (resolved)"`, in gate
  insertion order; pending gates render exactly as before.
- **`class_defs` / `header` styling injection:** `class_defs` adds
  Mermaid `classDef` statements after the `flowchart` line, and `header`
  adds preamble lines (e.g. `%%{init: ...}%%` directives) before it.
  `class_defs` go through the same sanitizer as node labels and gate
  annotations: double quotes become single quotes, brackets, braces,
  parentheses, pipes, angle brackets and line breaks become spaces, runs
  of spaces and tabs become one space, and leading and trailing
  whitespace is trimmed. Header lines are trusted caller input: control
  characters become spaces, runs of spaces and tabs become one space,
  and the ends are trimmed, nothing else. Node ids, edge endpoints and
  `direction` are emitted verbatim, and so is a class name that
  `node_class` returns.
- **Per-node status view in
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md):**
  plans now carry a `node_status` field — a named list keyed by node id
  covering the target closure in `topo_order` order — so consumers no
  longer re-derive why each node is blocked. Each entry exposes the
  derived structural `state` and `block_reason`, the `pending_gates` on
  the node’s inbound edges (edge insertion order, then gate insertion
  order), the propagated `external_hold` reason (`NULL` when none), the
  direct `upstream_blockers` (unique, incoming-edge insertion order),
  and final structural `eligible`. `eligible` is identical to membership
  in `plan$eligible` and deliberately stays `TRUE` under external holds,
  preserving the existing separation between structural eligibility and
  external blocking. Existing plan fields are unchanged; the new field
  is additive.

### Performance

- **Internal adjacency index:** traversals, topological ordering, state
  recomputation and planning build one adjacency index per call, in one
  pass over the edges, and look up each node’s neighbours and incoming
  edges in it. Before, every lookup scanned all edges. One more pass,
  over the gates, groups pending gates by edge, so per-edge gate lookups
  no longer scan all gates.
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md)
  builds the index once and shares it among the steps that look up
  neighbours; it still scans the gates to fill `plan$pending_gates`. The
  index is internal; public functions build it themselves.
  [`dagri_upstream()`](https://sims1253.github.io/dagriculture/reference/dagri_upstream.md)
  and
  [`dagri_downstream()`](https://sims1253.github.io/dagriculture/reference/dagri_downstream.md)
  still scan the edge list.

### Documentation

- **Serialization vignette:** added “Serialization and the Consumer
  Boundary”
  ([`vignette("serialization-boundary")`](https://sims1253.github.io/dagriculture/articles/serialization-boundary.md)):
  the graph snapshot shape, a canonical jsonlite writer/reader recipe
  (`auto_unbox`/`null`/`digits` options, `simplifyVector = FALSE`, null
  normalization, key/id consistency check), the recommended safe id
  pattern, the exact no-code boundary of
  [`dagri_validate_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_graph.md)
  on load (including the RDS path), and a direct statement that
  `param_schema` is declarative and not enforced against node params.
  `jsonlite` added to `Suggests`; the recipe is covered by tests.
- **Vignette: branching and comparing graphs:** the getting-started
  vignette now demonstrates forking a graph into two alternatives with
  the public mutators and reading
  [`dagri_graph_diff()`](https://sims1253.github.io/dagriculture/reference/dagri_graph_diff.md)
  results — structural added/removed id vectors as well as value-aware
  `include_values = TRUE` output with per-field before/after values for
  changed nodes, edges, and gates.
- **Vignette: Mermaid rendering:** the getting-started vignette now
  renders its running example with
  [`dagri_mermaid()`](https://sims1253.github.io/dagriculture/reference/dagri_mermaid.md)
  — the default output plus a customized one exercising `gate_label` and
  `class_defs`, and a `class.output = "mermaid"` chunk that
  documentation sites loading mermaid.js render as a live diagram while
  plain R documentation keeps the readable flowchart text.
- **[`dagri_update_node()`](https://sims1253.github.io/dagriculture/reference/dagri_update_node.md)
  replace semantics documented:** `params`/`metadata` **replace** the
  existing fields outright (use
  [`utils::modifyList()`](https://rdrr.io/r/utils/modifyList.html) to
  merge); the merge belongs in the consumer, not in this primitive.
- **Getting-started vignette:** added a Structural State Semantics
  section.
- **Decision record — generic execution layer:** documented that
  execution, caching, and artifact storage stay out of dagriculture (see
  `design/boundary-contract.md`).
- **Real package Title** in DESCRIPTION.
- **Complexity notes removed:** the help pages no longer claim O(V+E)
  for traversals, topological ordering, state recomputation and
  planning, or O(E) for
  [`dagri_upstream()`](https://sims1253.github.io/dagriculture/reference/dagri_upstream.md)
  and
  [`dagri_downstream()`](https://sims1253.github.io/dagriculture/reference/dagri_downstream.md).
  The code does not meet those bounds: every call validates the graph
  first, and the validation and the traversals use `%in%`,
  [`setdiff()`](https://rdrr.io/r/base/sets.html) and lookups by name in
  named lists, each of which takes time proportional to the length of
  the vector or list it searches.

## dagriculture 0.1.6

### Fixes

- **Error message consistency**:
  [`dagri_validate_node_ids()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_node_ids.md),
  [`dagri_validate_external_holds()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_external_holds.md),
  and
  [`dagri_pending_gates()`](https://sims1253.github.io/dagriculture/reference/dagri_pending_gates.md)
  now use `sprintf` to embed missing IDs in error messages, matching the
  pattern used by all other not-found errors.
- **Package metadata**: added explicit `Author` and `Maintainer` fields
  to `DESCRIPTION` for bare `R CMD check` compatibility alongside the
  existing `Authors@R` field.
- **Build ignore cleanup**: added `.desloppify`, `.factory`, `.Rcheck`,
  and `..Rcheck` to `.Rbuildignore`.

## dagriculture 0.1.5

### Fixes

- **`param_schema` validation**:
  [`dagri_kind()`](https://sims1253.github.io/dagriculture/reference/dagri_kind.md)
  now validates that `param_schema` is a named list or `NULL` before
  scanning it for closures, rejecting non-lists and unnamed inputs
  early.
- **DFS re-validation**: `dagri_dfs()` and
  [`dagri_topo_order()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order.md)
  no longer re-validate the graph on every iteration, improving
  performance for large reachability queries.
- **Subset validation in
  [`dagri_topo_order()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order.md)**:
  the `subset` argument is now validated and de-duplicated via
  [`dagri_validate_node_ids()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_node_ids.md)
  before building the topological sort.
- **Documentation**: fixed `edge_id` parameter name to `edge` in
  [`dagri_add_gate()`](https://sims1253.github.io/dagriculture/reference/dagri_add_gate.md)
  calls in README and doc vignette. Expanded
  [`dagri_validate_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_graph.md)
  description to document full validation scope.

## dagriculture 0.1.4

### Features

- **Graph validation**: all public functions now validate that the
  `graph` argument has the required structure
  ([`dagri_validate_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_graph.md)),
  producing a clear error instead of cryptic R failures on malformed
  input.
- **Input contract enforcement**:
  [`dagri_kind()`](https://sims1253.github.io/dagriculture/reference/dagri_kind.md)
  validates that `input_contract` is a named list with character or
  `NULL` values.
  [`dagri_add_node()`](https://sims1253.github.io/dagriculture/reference/dagri_add_node.md)
  checks that node `params` satisfy the kind’s `input_contract` at
  creation time.

## dagriculture 0.1.3

### Fixes

- **CI and structural helper linting**: fixed `.lintr` snapshot
  exclusions for current `lintr`, documented
  [`dagri_target_closure()`](https://sims1253.github.io/dagriculture/reference/dagri_target_closure.md)
  and
  [`dagri_pending_gates()`](https://sims1253.github.io/dagriculture/reference/dagri_pending_gates.md),
  updated
  [`dagri_terminal()`](https://sims1253.github.io/dagriculture/reference/dagri_terminal.md)
  docs for scoped targets, and shortened structural test fixture names
  to satisfy CI lint checks.

## dagriculture 0.1.2

### Fixes

- **Node deletion cleanup**:
  [`dagri_remove_node()`](https://sims1253.github.io/dagriculture/reference/dagri_remove_node.md)
  now removes incident edges and any gates attached to those edges,
  preventing dangling references after structural deletes.

## dagriculture 0.1.1

### Features

- **Planner-visible external holds**:
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md)
  now accepts caller-supplied `external_holds`, preserves structural
  `eligible` semantics, and returns propagated non-structural holds in
  `external_blocked` without mutating the graph.

## dagriculture 0.1.0

### Features

- **Constructors**: Functions to create and define kinds, registries,
  and the core graph structure
  ([`dagri_kind()`](https://sims1253.github.io/dagriculture/reference/dagri_kind.md),
  [`dagri_registry()`](https://sims1253.github.io/dagriculture/reference/dagri_registry.md),
  [`dagri_graph()`](https://sims1253.github.io/dagriculture/reference/dagri_graph.md)).
- **Graph Editing**: Implemented structural modifiers to
  add/remove/update nodes, edges, and explicit blockers called gates.
- **Topology Queries**: Topological sorting and traversal utilities
  (ancestors, descendants, upstream, downstream, roots, leaves,
  reachability).
- **Structural Planning**: Determine node eligibility and blocked
  reasons through declarative resolution without side-effects or
  executing runtime jobs
  ([`dagri_recompute_state()`](https://sims1253.github.io/dagriculture/reference/dagri_recompute_state.md),
  [`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md)).

### Internal

- All structures fully align with the plain-data spec and are serialized
  purely as nested named lists (JSON compatible).
- Defined explicit typed errors in
  [`abort_dagri()`](https://sims1253.github.io/dagriculture/reference/abort_dagri.md).
- Removed `hello()` template code.

## dagriculture 0.0.0.9000

- Initial development version.
