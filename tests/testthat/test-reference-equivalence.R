# Each block compares one algorithm with the slow reference in
# helper-reference-implementations.R on seeded random graphs.

describe("dagri_validate_graph() matches the per-record reference", {
  it("accepts and refuses exactly what the reference does", {
    set.seed(20261129)
    for (trial in seq_len(300)) {
      n <- sample(c(1:6, 20, 60), 1)
      graph <- ref_random_graph(n, m = sample(0:(3 * n), 1), acyclic = stats::runif(1) < 0.7)
      if (stats::runif(1) < 0.8) {
        graph <- ref_damage_graph(graph)
      }
      expect_identical(
        ref_outcome(dagri_validate_graph(graph)),
        ref_outcome(ref_validate_references(graph)),
        info = paste("trial", trial)
      )
    }
  })

  it("names the first offending record when several are bad", {
    set.seed(7)
    graph <- ref_random_graph(10, 15)
    graph$edges[[3]]$to <- "ghost_a"
    graph$edges[[9]]$from <- "ghost_b"
    expect_identical(
      ref_outcome(dagri_validate_graph(graph)),
      ref_outcome(ref_validate_references(graph))
    )
  })
})
