# Internal topological-order worker

Pure worker shared by
[`dagri_topo_order()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order.md)
and the planning/state internals. Callers must validate the graph and
build (or pass) the integer `index`.

## Usage

``` r
dagri_topo_order_impl(graph, subset = NULL, index)
```

## Arguments

- graph:

  A `dagri_graph`.

- subset:

  Optional subset of nodes; validated via
  [`dagri_validate_node_ids()`](https://sims1253.github.io/dagriculture/reference/dagri_validate_node_ids.md)
  when non-NULL.

- index:

  Integer index from
  [`dagri_index()`](https://sims1253.github.io/dagriculture/reference/dagri_index.md).

## Value

Character vector of node ids in topological order.

## Details

Kahn's algorithm over integer node positions: a node enters the queue
when the last of its distinct in-scope predecessors has been emitted,
and the queue is first in, first out, so the order is the one the
original string-keyed implementation produced.
