# Build the internal adjacency maps for a graph

Validates `graph` and returns its index as five named lists keyed by id,
each entry initialised to `character(0)`:

## Usage

``` r
dagri_adjacency(graph)
```

## Arguments

- graph:

  A `dagri_graph`.

## Value

A named list with components `forward`, `reverse`, `forward_edges`,
`reverse_edges` (each a named list keyed by node id), and
`pending_gate_ids_by_edge` (a named list keyed by edge id).

## Details

- `forward`: node -\> unique vector of downstream neighbor ids
  (`edge$from -> edge$to`), keyed by every node id

- `reverse`: node -\> unique vector of upstream neighbor ids
  (`edge$to -> edge$from`), keyed by every node id

- `forward_edges`: node -\> vector of outgoing edge ids (not uniqued;
  each edge is distinct), keyed by every node id

- `reverse_edges`: node -\> vector of incoming edge ids (not uniqued),
  keyed by every node id

- `pending_gate_ids_by_edge`: edge -\> vector of pending gate ids on
  that edge in gate insertion order, keyed by every edge id

This is a readable view of
[`dagri_index()`](https://sims1253.github.io/dagriculture/reference/dagri_index.md),
which the traversals use directly.
