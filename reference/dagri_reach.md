# Breadth-first reachability over the integer index

Visits the nodes reachable from each of `starts` in turn along `csr`
(`index$succ` for downstream, `index$pred` for upstream), sharing one
visited set. A node is listed when it is first discovered, so each
start's nodes appear in breadth-first order, neighbours in first-edge
order.

## Usage

``` r
dagri_reach(csr, starts, n, include_starts = FALSE, stop_at = 0L)
```

## Arguments

- csr:

  Neighbour rows from
  [`dagri_index()`](https://sims1253.github.io/dagriculture/reference/dagri_index.md).

- starts:

  Integer node positions.

- n:

  Number of nodes.

- include_starts:

  See Details.

- stop_at:

  Optional node position; the search returns as soon as it is
  discovered.

## Value

Integer node positions in visiting order.

## Details

With `include_starts = FALSE` a start is not marked as visited before
its search, so it is listed only if it is reachable from itself; this is
the order
[`dagri_ancestors()`](https://sims1253.github.io/dagriculture/reference/dagri_ancestors.md)
and
[`dagri_descendants()`](https://sims1253.github.io/dagriculture/reference/dagri_descendants.md)
have always returned. With `include_starts = TRUE` each start that is
not yet visited is listed before the nodes it reaches, which is the
target closure order.
