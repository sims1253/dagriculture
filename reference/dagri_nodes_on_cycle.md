# Nodes that lie on a cycle

Internal helper for the cycle error in
[`dagri_topo_order_impl()`](https://sims1253.github.io/dagriculture/reference/dagri_topo_order_impl.md).
The nodes Kahn's algorithm cannot emit include every in-scope cycle and
also the nodes downstream of one, which are on no cycle. A node is on a
cycle exactly when it can reach itself; every in-scope cycle lies inside
`stuck`, so the search stays inside `stuck`. Runs only when a cycle has
already been found.

## Usage

``` r
dagri_nodes_on_cycle(stuck, index)
```

## Arguments

- stuck:

  Integer positions of the nodes Kahn's algorithm did not emit.

- index:

  Integer index from
  [`dagri_index()`](https://sims1253.github.io/dagriculture/reference/dagri_index.md).

## Value

The positions in `stuck` that can reach themselves, in `stuck` order.

## Details

A node reaches itself inside `stuck` exactly when its strongly connected
component of the subgraph induced by `stuck` has more than one node, or
it has an edge to itself. The components come from one pass of Tarjan's
algorithm, written with explicit stacks so deep graphs cannot overflow
R's call stack.
