# Benchmarks

`bench.R` times every exported operation on generated graphs of seven shapes
(chain, fan, layered, dense, parallel edges, and two with a gate on every
edge: `gated` and `gated_fan`) at 100 to 100 000 nodes, plus building a chain
by repeated single edits and refusing invalid graphs (each kind of record the
validator reports, placed first, in the middle and last). `report.R` turns
one CSV, or a before/after pair, into a table of times, allocations and
growth exponents.

Both scripts need the `bench` package. Install the checkouts you want to
compare into separate libraries, so that the timed code is byte-compiled as
users get it:

```sh
R CMD INSTALL -l ~/lib-before path/to/old-checkout
R CMD INSTALL -l ~/lib-after .
Rscript design/benchmarks/bench.R --lib=~/lib-before --out=before.csv
Rscript design/benchmarks/bench.R --lib=~/lib-after --out=after.csv
Rscript design/benchmarks/report.R before.csv after.csv > report.md
```

`--sizes`, `--shapes`, `--ops` (a regular expression over operation names),
`--budget` (seconds; an operation slower than this at one size is skipped at
larger sizes, and a single call is interrupted after six times this) and
`--loop-sizes` narrow a run. Rscript reads a script as it runs it, so copy
`bench.R` elsewhere before starting long runs if you may edit it meanwhile.
The directory is excluded from the package build.

`results.md` is the run that motivated and checked the performance work on
`perf/measure-and-fix`; its header says how it was produced. The raw CSVs are
not kept: rerun the commands above with the settings it names to regenerate
them.
