# Benchmarks

`bench.R` times every exported operation on generated graphs of five shapes
(chain, fan, layered, dense, parallel edges) at 100 to 100 000 nodes, plus
building a chain by repeated single edits. `report.R` turns one CSV, or a
before/after pair, into a table of times, allocations and growth exponents.

Both scripts need the `bench` package. Install the checkouts you want to
compare into separate libraries, so that the timed code is byte-compiled as
users get it:

```sh
R CMD INSTALL -l /tmp/lib-before path/to/old-checkout
R CMD INSTALL -l /tmp/lib-after .
Rscript design/benchmarks/bench.R --lib=/tmp/lib-before --out=before.csv
Rscript design/benchmarks/bench.R --lib=/tmp/lib-after --out=after.csv
Rscript design/benchmarks/report.R before.csv after.csv > report.md
```

`--sizes`, `--shapes`, `--ops` (a regular expression over operation names),
`--budget` (seconds; an operation slower than this at one size is skipped at
larger sizes, and a single call is interrupted after six times this) and
`--loop-sizes` narrow a run. The directory is excluded from the package
build.

`results-2026-11.md` is the run that motivated and checked the performance
work on `perf/measure-and-fix`, with its raw CSVs next to it.
