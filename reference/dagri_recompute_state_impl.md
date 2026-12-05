# Recompute graph state against a pre-built index

Pure worker shared by
[`dagri_recompute_state()`](https://sims1253.github.io/dagriculture/reference/dagri_recompute_state.md)
and
[`dagri_plan()`](https://sims1253.github.io/dagriculture/reference/dagri_plan.md).
Returns a new graph value with `state`/`block_reason` rewritten in
topological order: a node is blocked by `"upstream_blocked"` when the
source of any incoming edge is not ready, otherwise by `"gate"` when any
incoming edge carries a pending gate, and is ready otherwise.

## Usage

``` r
dagri_recompute_state_impl(graph, index)
```

## Arguments

- graph:

  A `dagri_graph`.

- index:

  Integer index from
  [`dagri_index()`](https://sims1253.github.io/dagriculture/reference/dagri_index.md).

## Value

A new `dagri_graph` value with derived node states.
