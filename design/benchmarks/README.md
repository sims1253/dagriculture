# Benchmarks

`bench.R` times the graph-taking exported operations (all exported functions
except the three lightweight constructors `dagri_graph()`, `dagri_kind()`, and
`dagri_registry()`, plus internal `validate_graph` and the `print` methods) on
generated graphs of seven shapes (chain, fan, layered, dense, parallel edges,
and two with a gate on every edge: `gated` and `gated_fan`) at 100 to 100 000
nodes, plus building a chain by repeated single edits and refusing invalid
graphs (each kind of record the validator reports, placed first, in the middle
and last). `report.R` turns one CSV, or a before/after pair, into a table of
times, allocations and growth exponents.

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

To run one process per shape and aggregate the per-shape CSVs the way
`results.md` was produced (for `side` in `before` and `after`, with matching
`lib`):

```sh
for side in before after; do
  lib=~/lib-$side
  Rscript design/benchmarks/bench.R --lib="$lib" --shapes=chain \
    --loop-sizes=100,300,1000,3000,10000 --out="${side}-chain.csv"
  Rscript design/benchmarks/bench.R --lib="$lib" --shapes=layered \
    --ops='^(dagri_|validate|print|reject_)' --out="${side}-layered.csv"
  for shape in fan dense parallel gated gated_fan; do
    Rscript design/benchmarks/bench.R --lib="$lib" --shapes="$shape" \
      --ops='^(dagri_|validate|print)' --out="${side}-${shape}.csv"
  done
  head -n 1 "${side}-chain.csv" > "${side}.csv"
  for shape in chain fan layered dense parallel gated gated_fan; do
    tail -n +2 "${side}-${shape}.csv" >> "${side}.csv"
  done
done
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
not kept: rerun the per-shape commands above with the commits it names to
regenerate them.
