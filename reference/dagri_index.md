# Build the internal integer index of a graph

Callers must have validated `graph`. Edges are indexed by their position
in `names(graph$edges)` (an edge list without names has no indexed
edges) and gates by their position in `names(graph$gates)`; a repeated
name refers to its first record, as `[[` does.

## Usage

``` r
dagri_index(graph)
```

## Arguments

- graph:

  A validated `dagri_graph`.

## Value

A list with

- `node_ids`, `edge_ids`, `gate_ids`: character vectors;

- `edge_from`, `edge_to`: node positions of each edge's endpoints;

- `out`, `inc`: edge rows by source and by target node (`dagri_csr()`);

- `succ`, `pred`: neighbour rows, one entry per distinct (from, to) pair
  in first-edge order, by source and by target node;

- `pending`: pending gate positions grouped by edge position, in gate
  insertion order (`dagri_csr()` rows over edges).
