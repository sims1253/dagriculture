# Benchmark results

`origin/master` at 64a114b ("before") against `perf/measure-and-fix` at
1935946 ("after"), each installed into its own library and run with `bench.R`
at the default settings: budget 5 s, a single call interrupted after 30 s,
sizes 100 to 100 000 nodes, single-edit chain builds of 100 to 10 000 nodes.
The timed operations cover all graph-taking exported functions (excluding the
three lightweight constructors `dagri_graph()`, `dagri_kind()`, and
`dagri_registry()`), plus internal `validate_graph` and the `print` methods.
Each side ran one process per shape, with options

- `chain`: all operations, `--loop-sizes=100,300,1000,3000,10000`, `--out=<side>-chain.csv`;
- `layered`: `--ops='^(dagri_|validate|print|reject_)'`, `--out=<side>-layered.csv`;
- every other shape (`fan`, `dense`, `parallel`, `gated`, `gated_fan`): `--ops='^(dagri_|validate|print)'`, `--out=<side>-<shape>.csv`;

and concatenated the per-shape CSVs (keeping one header row) into `before.csv`
and `after.csv` (exact commands in `README.md`), then ran
`report.R before.csv after.csv`.

The machine (12 cores, Linux, R 4.6.2) ran both sides at once, 14 benchmark
processes, alongside other work; absolute times are slower than on an idle
machine and can differ by up to a factor of two between neighbouring rows,
so growth exponents above about 1.3 with linear memory are worth a second
run before they are believed (the gate-shape rows with time exponents of
1.3-1.6 measured 1.02-1.13 when rerun). "skipped" means the operation
exceeded the 5 s budget at the previous size; "> 30 s" means a single call
was interrupted. Allocations are only measured for calls under the budget.

| operation | shape | V | E | before | mem before | after | mem after |
|---|---|---:|---:|---:|---:|---:|---:|
| validate_graph | chain | 100 | 99 | 9.0 ms | 433 kB | 510 µs | 12 kB |
| validate_graph | chain | 1000 | 999 | 346.6 ms | 37.4 MB | 3.8 ms | 112 kB |
| validate_graph | chain | 10000 | 9999 | > 30 s | - | 74.7 ms | 1.3 MB |
| validate_graph | chain | 100000 | 99999 | skipped | - | 662.5 ms | 11.8 MB |
| validate_graph | fan | 100 | 99 | 8.4 ms | 433 kB | 279 µs | 12 kB |
| validate_graph | fan | 1000 | 999 | 201.5 ms | 37.4 MB | 1.9 ms | 112 kB |
| validate_graph | fan | 10000 | 9999 | 20.86 s | - | 51.8 ms | 1.3 MB |
| validate_graph | fan | 100000 | 99999 | skipped | - | 541.9 ms | 11.8 MB |
| validate_graph | layered | 100 | 270 | 40.8 ms | 1.2 MB | 1.1 ms | 27 kB |
| validate_graph | layered | 1000 | 2904 | 611.3 ms | 113.1 MB | 11.9 ms | 272 kB |
| validate_graph | layered | 10000 | 29700 | > 30 s | - | 184.2 ms | 2.8 MB |
| validate_graph | layered | 100000 | 299052 | skipped | - | 776.1 ms | 29.1 MB |
| validate_graph | dense | 100 | 2175 | 193.6 ms | 13.1 MB | 8.7 ms | 192 kB |
| validate_graph | dense | 1000 | 24675 | 7.62 s | - | 115.0 ms | 2.0 MB |
| validate_graph | dense | 10000 | 249675 | skipped | - | 1.21 s | 20.2 MB |
| validate_graph | parallel | 100 | 396 | 40.0 ms | 1.8 MB | 1.6 ms | 37 kB |
| validate_graph | parallel | 1000 | 3996 | 1.09 s | 159.2 MB | 14.4 ms | 349 kB |
| validate_graph | parallel | 10000 | 39996 | > 30 s | - | 511.4 ms | 3.8 MB |
| validate_graph | parallel | 100000 | 399996 | skipped | - | 1.95 s | 36.2 MB |
| validate_graph | gated | 100 | 396 | 52.9 ms | 3.0 MB | 2.3 ms | 47 kB |
| validate_graph | gated | 1000 | 3996 | 784.2 ms | 274.3 MB | 15.3 ms | 450 kB |
| validate_graph | gated | 10000 | 39996 | > 30 s | - | 478.9 ms | 4.8 MB |
| validate_graph | gated | 100000 | 399996 | skipped | - | 6.04 s | - |
| validate_graph | gated_fan | 100 | 99 | 9.5 ms | 508 kB | 336 µs | 15 kB |
| validate_graph | gated_fan | 1000 | 999 | 219.8 ms | 44.6 MB | 4.9 ms | 138 kB |
| validate_graph | gated_fan | 10000 | 9999 | 23.13 s | - | 60.6 ms | 1.5 MB |
| validate_graph | gated_fan | 100000 | 99999 | skipped | - | 822.2 ms | 14.3 MB |
| dagri_node | chain | 100 | 99 | 8.5 ms | 434 kB | 302 µs | 13 kB |
| dagri_node | chain | 1000 | 999 | 241.4 ms | 37.4 MB | 3.9 ms | 120 kB |
| dagri_node | chain | 10000 | 9999 | > 30 s | - | 93.4 ms | 1.3 MB |
| dagri_node | chain | 100000 | 99999 | skipped | - | 521.9 ms | 12.6 MB |
| dagri_node | fan | 100 | 99 | 11.2 ms | 434 kB | 508 µs | 13 kB |
| dagri_node | fan | 1000 | 999 | 257.3 ms | 37.4 MB | 1.8 ms | 120 kB |
| dagri_node | fan | 10000 | 9999 | 25.03 s | - | 48.2 ms | 1.3 MB |
| dagri_node | fan | 100000 | 99999 | skipped | - | 622.7 ms | 12.6 MB |
| dagri_node | layered | 100 | 270 | 27.2 ms | 1.2 MB | 1.1 ms | 28 kB |
| dagri_node | layered | 1000 | 2904 | 806.3 ms | 113.1 MB | 13.3 ms | 280 kB |
| dagri_node | layered | 10000 | 29700 | > 30 s | - | 189.3 ms | 2.9 MB |
| dagri_node | layered | 100000 | 299052 | skipped | - | 790.6 ms | 29.9 MB |
| dagri_node | dense | 100 | 2175 | 271.6 ms | 13.1 MB | 6.9 ms | 192 kB |
| dagri_node | dense | 1000 | 24675 | 9.01 s | - | 108.5 ms | 2.1 MB |
| dagri_node | dense | 10000 | 249675 | skipped | - | 1.56 s | 20.3 MB |
| dagri_node | parallel | 100 | 396 | 32.4 ms | 1.8 MB | 1.3 ms | 38 kB |
| dagri_node | parallel | 1000 | 3996 | 875.0 ms | 159.2 MB | 14.4 ms | 357 kB |
| dagri_node | parallel | 10000 | 39996 | > 30 s | - | 194.4 ms | 3.9 MB |
| dagri_node | parallel | 100000 | 399996 | skipped | - | 3.19 s | 37.0 MB |
| dagri_node | gated | 100 | 396 | 49.1 ms | 3.0 MB | 1.2 ms | 48 kB |
| dagri_node | gated | 1000 | 3996 | 1.51 s | 274.3 MB | 21.0 ms | 458 kB |
| dagri_node | gated | 10000 | 39996 | > 30 s | - | 289.5 ms | 4.9 MB |
| dagri_node | gated | 100000 | 399996 | skipped | - | 2.65 s | 47.1 MB |
| dagri_node | gated_fan | 100 | 99 | 15.2 ms | 509 kB | 801 µs | 16 kB |
| dagri_node | gated_fan | 1000 | 999 | 209.0 ms | 44.6 MB | 5.3 ms | 146 kB |
| dagri_node | gated_fan | 10000 | 9999 | 22.24 s | - | 62.7 ms | 1.6 MB |
| dagri_node | gated_fan | 100000 | 99999 | skipped | - | 733.6 ms | 15.1 MB |
| dagri_edge | chain | 100 | 99 | 11.5 ms | 434 kB | 523 µs | 13 kB |
| dagri_edge | chain | 1000 | 999 | 293.6 ms | 37.4 MB | 3.5 ms | 120 kB |
| dagri_edge | chain | 10000 | 9999 | 30.05 s | - | 77.0 ms | 1.3 MB |
| dagri_edge | chain | 100000 | 99999 | skipped | - | 595.6 ms | 12.6 MB |
| dagri_edge | fan | 100 | 99 | 9.5 ms | 434 kB | 296 µs | 13 kB |
| dagri_edge | fan | 1000 | 999 | 275.2 ms | 37.4 MB | 3.4 ms | 120 kB |
| dagri_edge | fan | 10000 | 9999 | > 30 s | - | 49.3 ms | 1.3 MB |
| dagri_edge | fan | 100000 | 99999 | skipped | - | 661.2 ms | 12.6 MB |
| dagri_edge | layered | 100 | 270 | 23.0 ms | 1.2 MB | 1.1 ms | 30 kB |
| dagri_edge | layered | 1000 | 2904 | 485.0 ms | 113.2 MB | 13.1 ms | 295 kB |
| dagri_edge | layered | 10000 | 29700 | > 30 s | - | 181.4 ms | 3.0 MB |
| dagri_edge | layered | 100000 | 299052 | skipped | - | 820.6 ms | 31.5 MB |
| dagri_edge | dense | 100 | 2175 | 374.0 ms | 13.1 MB | 7.5 ms | 209 kB |
| dagri_edge | dense | 1000 | 24675 | 10.18 s | - | 106.2 ms | 2.2 MB |
| dagri_edge | dense | 10000 | 249675 | skipped | - | 1.72 s | 22.2 MB |
| dagri_edge | parallel | 100 | 396 | 33.2 ms | 1.8 MB | 1.7 ms | 40 kB |
| dagri_edge | parallel | 1000 | 3996 | 1.14 s | 159.2 MB | 14.8 ms | 381 kB |
| dagri_edge | parallel | 10000 | 39996 | > 30 s | - | 190.9 ms | 4.1 MB |
| dagri_edge | parallel | 100000 | 399996 | skipped | - | 2.24 s | 39.4 MB |
| dagri_edge | gated | 100 | 396 | 40.8 ms | 3.0 MB | 2.2 ms | 50 kB |
| dagri_edge | gated | 1000 | 3996 | 1.35 s | 274.3 MB | 21.7 ms | 482 kB |
| dagri_edge | gated | 10000 | 39996 | > 30 s | - | 325.5 ms | 5.1 MB |
| dagri_edge | gated | 100000 | 399996 | skipped | - | 3.44 s | 49.5 MB |
| dagri_edge | gated_fan | 100 | 99 | 10.9 ms | 509 kB | 688 µs | 16 kB |
| dagri_edge | gated_fan | 1000 | 999 | 332.0 ms | 44.6 MB | 5.4 ms | 146 kB |
| dagri_edge | gated_fan | 10000 | 9999 | 25.61 s | - | 57.3 ms | 1.6 MB |
| dagri_edge | gated_fan | 100000 | 99999 | skipped | - | 773.3 ms | 15.1 MB |
| dagri_gate | chain | 100 | 99 | 16.2 ms | 433 kB | 531 µs | 12 kB |
| dagri_gate | chain | 1000 | 999 | 309.6 ms | 37.4 MB | 4.0 ms | 113 kB |
| dagri_gate | chain | 10000 | 9999 | 25.26 s | - | 94.0 ms | 1.3 MB |
| dagri_gate | chain | 100000 | 99999 | skipped | - | 536.5 ms | 11.9 MB |
| dagri_gate | fan | 100 | 99 | 10.4 ms | 433 kB | 548 µs | 12 kB |
| dagri_gate | fan | 1000 | 999 | 243.4 ms | 37.4 MB | 1.8 ms | 113 kB |
| dagri_gate | fan | 10000 | 9999 | > 30 s | - | 49.8 ms | 1.3 MB |
| dagri_gate | fan | 100000 | 99999 | skipped | - | 670.9 ms | 11.9 MB |
| dagri_gate | layered | 100 | 270 | 22.5 ms | 1.2 MB | 1.1 ms | 28 kB |
| dagri_gate | layered | 1000 | 2904 | 800.1 ms | 113.1 MB | 12.3 ms | 274 kB |
| dagri_gate | layered | 10000 | 29700 | > 30 s | - | 178.7 ms | 2.8 MB |
| dagri_gate | layered | 100000 | 299052 | skipped | - | 815.3 ms | 29.3 MB |
| dagri_gate | dense | 100 | 2175 | 301.8 ms | 13.1 MB | 8.1 ms | 193 kB |
| dagri_gate | dense | 1000 | 24675 | 9.23 s | - | 101.7 ms | 2.1 MB |
| dagri_gate | dense | 10000 | 249675 | skipped | - | 1.79 s | 20.4 MB |
| dagri_gate | parallel | 100 | 396 | 40.3 ms | 1.8 MB | 1.7 ms | 37 kB |
| dagri_gate | parallel | 1000 | 3996 | 559.9 ms | 159.2 MB | 14.7 ms | 352 kB |
| dagri_gate | parallel | 10000 | 39996 | > 30 s | - | 234.2 ms | 3.8 MB |
| dagri_gate | parallel | 100000 | 399996 | skipped | - | 1.98 s | 36.5 MB |
| dagri_gate | gated | 100 | 396 | 54.9 ms | 3.0 MB | 2.1 ms | 50 kB |
| dagri_gate | gated | 1000 | 3996 | 3.74 s | 274.3 MB | 23.6 ms | 482 kB |
| dagri_gate | gated | 10000 | 39996 | > 30 s | - | 378.1 ms | 5.1 MB |
| dagri_gate | gated | 100000 | 399996 | skipped | - | 3.26 s | 49.5 MB |
| dagri_gate | gated_fan | 100 | 99 | 14.7 ms | 509 kB | 696 µs | 16 kB |
| dagri_gate | gated_fan | 1000 | 999 | 355.1 ms | 44.6 MB | 4.8 ms | 146 kB |
| dagri_gate | gated_fan | 10000 | 9999 | 20.88 s | - | 62.3 ms | 1.6 MB |
| dagri_gate | gated_fan | 100000 | 99999 | skipped | - | 838.1 ms | 15.1 MB |
| dagri_nodes | chain | 100 | 99 | 12.9 ms | 433 kB | 330 µs | 12 kB |
| dagri_nodes | chain | 1000 | 999 | 245.9 ms | 37.4 MB | 3.7 ms | 112 kB |
| dagri_nodes | chain | 10000 | 9999 | 21.97 s | - | 103.8 ms | 1.3 MB |
| dagri_nodes | chain | 100000 | 99999 | skipped | - | 488.6 ms | 11.8 MB |
| dagri_nodes | fan | 100 | 99 | 12.1 ms | 433 kB | 318 µs | 12 kB |
| dagri_nodes | fan | 1000 | 999 | 210.6 ms | 37.4 MB | 3.5 ms | 112 kB |
| dagri_nodes | fan | 10000 | 9999 | 29.38 s | - | 47.6 ms | 1.3 MB |
| dagri_nodes | fan | 100000 | 99999 | skipped | - | 511.9 ms | 11.8 MB |
| dagri_nodes | layered | 100 | 270 | 28.1 ms | 1.2 MB | 1.0 ms | 27 kB |
| dagri_nodes | layered | 1000 | 2904 | 556.1 ms | 113.1 MB | 12.5 ms | 272 kB |
| dagri_nodes | layered | 10000 | 29700 | > 30 s | - | 211.7 ms | 2.8 MB |
| dagri_nodes | layered | 100000 | 299052 | skipped | - | 814.3 ms | 29.1 MB |
| dagri_nodes | dense | 100 | 2175 | 246.5 ms | 13.1 MB | 8.3 ms | 192 kB |
| dagri_nodes | dense | 1000 | 24675 | 11.36 s | - | 106.9 ms | 2.0 MB |
| dagri_nodes | dense | 10000 | 249675 | skipped | - | 1.67 s | 20.2 MB |
| dagri_nodes | parallel | 100 | 396 | 49.3 ms | 1.8 MB | 1.6 ms | 37 kB |
| dagri_nodes | parallel | 1000 | 3996 | 1.04 s | 159.2 MB | 15.5 ms | 349 kB |
| dagri_nodes | parallel | 10000 | 39996 | > 30 s | - | 286.6 ms | 3.8 MB |
| dagri_nodes | parallel | 100000 | 399996 | skipped | - | 2.31 s | 36.2 MB |
| dagri_nodes | gated | 100 | 396 | 53.1 ms | 3.0 MB | 2.2 ms | 47 kB |
| dagri_nodes | gated | 1000 | 3996 | 2.46 s | 274.3 MB | 25.9 ms | 450 kB |
| dagri_nodes | gated | 10000 | 39996 | > 30 s | - | 459.2 ms | 4.8 MB |
| dagri_nodes | gated | 100000 | 399996 | skipped | - | 3.99 s | 46.3 MB |
| dagri_nodes | gated_fan | 100 | 99 | 16.7 ms | 508 kB | 707 µs | 15 kB |
| dagri_nodes | gated_fan | 1000 | 999 | 322.1 ms | 44.6 MB | 2.9 ms | 138 kB |
| dagri_nodes | gated_fan | 10000 | 9999 | 25.72 s | - | 68.1 ms | 1.5 MB |
| dagri_nodes | gated_fan | 100000 | 99999 | skipped | - | 867.2 ms | 14.3 MB |
| dagri_edges | chain | 100 | 99 | 7.6 ms | 433 kB | 554 µs | 12 kB |
| dagri_edges | chain | 1000 | 999 | 310.0 ms | 37.4 MB | 3.2 ms | 112 kB |
| dagri_edges | chain | 10000 | 9999 | 22.94 s | - | 116.5 ms | 1.3 MB |
| dagri_edges | chain | 100000 | 99999 | skipped | - | 543.4 ms | 11.8 MB |
| dagri_edges | fan | 100 | 99 | 11.6 ms | 433 kB | 525 µs | 12 kB |
| dagri_edges | fan | 1000 | 999 | 248.4 ms | 37.4 MB | 3.5 ms | 112 kB |
| dagri_edges | fan | 10000 | 9999 | 26.78 s | - | 46.1 ms | 1.3 MB |
| dagri_edges | fan | 100000 | 99999 | skipped | - | 550.6 ms | 11.8 MB |
| dagri_edges | layered | 100 | 270 | 30.3 ms | 1.2 MB | 746 µs | 27 kB |
| dagri_edges | layered | 1000 | 2904 | 904.6 ms | 113.1 MB | 12.1 ms | 272 kB |
| dagri_edges | layered | 10000 | 29700 | > 30 s | - | 164.1 ms | 2.8 MB |
| dagri_edges | layered | 100000 | 299052 | skipped | - | 814.5 ms | 29.1 MB |
| dagri_edges | dense | 100 | 2175 | 247.6 ms | 13.1 MB | 8.3 ms | 192 kB |
| dagri_edges | dense | 1000 | 24675 | 11.91 s | - | 100.0 ms | 2.0 MB |
| dagri_edges | dense | 10000 | 249675 | skipped | - | 1.58 s | 20.2 MB |
| dagri_edges | parallel | 100 | 396 | 45.0 ms | 1.8 MB | 1.5 ms | 37 kB |
| dagri_edges | parallel | 1000 | 3996 | 1.20 s | 159.2 MB | 15.6 ms | 349 kB |
| dagri_edges | parallel | 10000 | 39996 | > 30 s | - | 209.1 ms | 3.8 MB |
| dagri_edges | parallel | 100000 | 399996 | skipped | - | 2.08 s | 36.2 MB |
| dagri_edges | gated | 100 | 396 | 59.6 ms | 3.0 MB | 2.2 ms | 47 kB |
| dagri_edges | gated | 1000 | 3996 | 2.40 s | 274.3 MB | 24.2 ms | 450 kB |
| dagri_edges | gated | 10000 | 39996 | > 30 s | - | 364.5 ms | 4.8 MB |
| dagri_edges | gated | 100000 | 399996 | skipped | - | 4.28 s | 46.3 MB |
| dagri_edges | gated_fan | 100 | 99 | 15.9 ms | 508 kB | 670 µs | 15 kB |
| dagri_edges | gated_fan | 1000 | 999 | 298.9 ms | 44.6 MB | 5.2 ms | 138 kB |
| dagri_edges | gated_fan | 10000 | 9999 | 23.93 s | - | 62.2 ms | 1.5 MB |
| dagri_edges | gated_fan | 100000 | 99999 | skipped | - | 1.03 s | 14.3 MB |
| dagri_gates | chain | 100 | 99 | 12.8 ms | 433 kB | 543 µs | 12 kB |
| dagri_gates | chain | 1000 | 999 | 330.0 ms | 37.4 MB | 3.9 ms | 112 kB |
| dagri_gates | chain | 10000 | 9999 | 15.30 s | - | 116.9 ms | 1.3 MB |
| dagri_gates | chain | 100000 | 99999 | skipped | - | 582.4 ms | 11.8 MB |
| dagri_gates | fan | 100 | 99 | 8.3 ms | 433 kB | 510 µs | 12 kB |
| dagri_gates | fan | 1000 | 999 | 195.3 ms | 37.4 MB | 2.0 ms | 112 kB |
| dagri_gates | fan | 10000 | 9999 | 22.74 s | - | 47.1 ms | 1.3 MB |
| dagri_gates | fan | 100000 | 99999 | skipped | - | 628.2 ms | 11.8 MB |
| dagri_gates | layered | 100 | 270 | 25.2 ms | 1.2 MB | 1.1 ms | 27 kB |
| dagri_gates | layered | 1000 | 2904 | 710.5 ms | 113.1 MB | 13.3 ms | 272 kB |
| dagri_gates | layered | 10000 | 29700 | > 30 s | - | 142.0 ms | 2.8 MB |
| dagri_gates | layered | 100000 | 299052 | skipped | - | 812.7 ms | 29.1 MB |
| dagri_gates | dense | 100 | 2175 | 236.0 ms | 13.1 MB | 8.3 ms | 192 kB |
| dagri_gates | dense | 1000 | 24675 | 12.66 s | - | 87.1 ms | 2.0 MB |
| dagri_gates | dense | 10000 | 249675 | skipped | - | 1.18 s | 20.2 MB |
| dagri_gates | parallel | 100 | 396 | 40.2 ms | 1.8 MB | 1.5 ms | 37 kB |
| dagri_gates | parallel | 1000 | 3996 | 2.01 s | 159.2 MB | 15.8 ms | 349 kB |
| dagri_gates | parallel | 10000 | 39996 | > 30 s | - | 619.0 ms | 3.8 MB |
| dagri_gates | parallel | 100000 | 399996 | skipped | - | 2.02 s | 36.2 MB |
| dagri_gates | gated | 100 | 396 | 45.5 ms | 3.0 MB | 2.3 ms | 47 kB |
| dagri_gates | gated | 1000 | 3996 | 2.38 s | 274.3 MB | 23.3 ms | 450 kB |
| dagri_gates | gated | 10000 | 39996 | > 30 s | - | 395.0 ms | 4.8 MB |
| dagri_gates | gated | 100000 | 399996 | skipped | - | 9.22 s | 46.3 MB |
| dagri_gates | gated_fan | 100 | 99 | 17.7 ms | 508 kB | 665 µs | 15 kB |
| dagri_gates | gated_fan | 1000 | 999 | 281.4 ms | 44.6 MB | 2.9 ms | 138 kB |
| dagri_gates | gated_fan | 10000 | 9999 | 19.44 s | - | 44.6 ms | 1.5 MB |
| dagri_gates | gated_fan | 100000 | 99999 | skipped | - | 1.63 s | 14.3 MB |
| dagri_upstream | chain | 100 | 99 | 13.6 ms | 438 kB | 761 µs | 17 kB |
| dagri_upstream | chain | 1000 | 999 | 260.2 ms | 37.4 MB | 5.8 ms | 157 kB |
| dagri_upstream | chain | 10000 | 9999 | 14.88 s | - | 95.1 ms | 1.7 MB |
| dagri_upstream | chain | 100000 | 99999 | skipped | - | 817.8 ms | 16.2 MB |
| dagri_upstream | fan | 100 | 99 | 11.0 ms | 438 kB | 760 µs | 17 kB |
| dagri_upstream | fan | 1000 | 999 | 283.9 ms | 37.4 MB | 5.1 ms | 157 kB |
| dagri_upstream | fan | 10000 | 9999 | 21.15 s | - | 63.2 ms | 1.7 MB |
| dagri_upstream | fan | 100000 | 99999 | skipped | - | 905.7 ms | 16.2 MB |
| dagri_upstream | layered | 100 | 270 | 18.9 ms | 1.2 MB | 1.4 ms | 38 kB |
| dagri_upstream | layered | 1000 | 2904 | 938.7 ms | 113.2 MB | 20.7 ms | 385 kB |
| dagri_upstream | layered | 10000 | 29700 | > 30 s | - | 228.0 ms | 3.9 MB |
| dagri_upstream | layered | 100000 | 299052 | skipped | - | 1.17 s | 40.6 MB |
| dagri_upstream | dense | 100 | 2175 | 289.8 ms | 13.2 MB | 10.1 ms | 272 kB |
| dagri_upstream | dense | 1000 | 24675 | 7.91 s | - | 142.4 ms | 2.9 MB |
| dagri_upstream | dense | 10000 | 249675 | skipped | - | 2.15 s | 29.3 MB |
| dagri_upstream | parallel | 100 | 396 | 49.5 ms | 1.8 MB | 2.4 ms | 52 kB |
| dagri_upstream | parallel | 1000 | 3996 | 2.30 s | 159.3 MB | 24.2 ms | 501 kB |
| dagri_upstream | parallel | 10000 | 39996 | > 30 s | - | 576.6 ms | 5.3 MB |
| dagri_upstream | parallel | 100000 | 399996 | skipped | - | 3.17 s | 51.4 MB |
| dagri_upstream | gated | 100 | 396 | 71.6 ms | 3.0 MB | 3.1 ms | 62 kB |
| dagri_upstream | gated | 1000 | 3996 | 2.47 s | 274.4 MB | 36.1 ms | 602 kB |
| dagri_upstream | gated | 10000 | 39996 | > 30 s | - | 412.3 ms | 6.3 MB |
| dagri_upstream | gated | 100000 | 399996 | skipped | - | 3.54 s | 61.5 MB |
| dagri_upstream | gated_fan | 100 | 99 | 8.3 ms | 512 kB | 473 µs | 20 kB |
| dagri_upstream | gated_fan | 1000 | 999 | 324.2 ms | 44.7 MB | 7.0 ms | 182 kB |
| dagri_upstream | gated_fan | 10000 | 9999 | 17.43 s | - | 60.9 ms | 2.0 MB |
| dagri_upstream | gated_fan | 100000 | 99999 | skipped | - | 1.52 s | 18.7 MB |
| dagri_downstream | chain | 100 | 99 | 7.5 ms | 438 kB | 731 µs | 17 kB |
| dagri_downstream | chain | 1000 | 999 | 181.4 ms | 37.4 MB | 5.9 ms | 157 kB |
| dagri_downstream | chain | 10000 | 9999 | 13.48 s | - | 83.5 ms | 1.7 MB |
| dagri_downstream | chain | 100000 | 99999 | skipped | - | 805.2 ms | 16.2 MB |
| dagri_downstream | fan | 100 | 99 | 11.4 ms | 443 kB | 463 µs | 22 kB |
| dagri_downstream | fan | 1000 | 999 | 224.1 ms | 37.5 MB | 6.3 ms | 205 kB |
| dagri_downstream | fan | 10000 | 9999 | 20.05 s | - | 79.0 ms | 2.2 MB |
| dagri_downstream | fan | 100000 | 99999 | skipped | - | 1.00 s | 21.3 MB |
| dagri_downstream | layered | 100 | 270 | 37.7 ms | 1.2 MB | 1.3 ms | 38 kB |
| dagri_downstream | layered | 1000 | 2904 | 1.58 s | 113.2 MB | 19.8 ms | 385 kB |
| dagri_downstream | layered | 10000 | 29700 | > 30 s | - | 280.4 ms | 3.9 MB |
| dagri_downstream | layered | 100000 | 299052 | skipped | - | 1.13 s | 40.6 MB |
| dagri_downstream | dense | 100 | 2175 | 299.5 ms | 13.2 MB | 10.3 ms | 275 kB |
| dagri_downstream | dense | 1000 | 24675 | 8.84 s | - | 179.1 ms | 2.9 MB |
| dagri_downstream | dense | 10000 | 249675 | skipped | - | 1.92 s | 29.3 MB |
| dagri_downstream | parallel | 100 | 396 | 58.3 ms | 1.8 MB | 2.4 ms | 52 kB |
| dagri_downstream | parallel | 1000 | 3996 | 2.06 s | 159.3 MB | 24.0 ms | 501 kB |
| dagri_downstream | parallel | 10000 | 39996 | > 30 s | - | 353.0 ms | 5.3 MB |
| dagri_downstream | parallel | 100000 | 399996 | skipped | - | 3.83 s | 51.4 MB |
| dagri_downstream | gated | 100 | 396 | 68.4 ms | 3.0 MB | 2.9 ms | 62 kB |
| dagri_downstream | gated | 1000 | 3996 | 2.47 s | 274.4 MB | 42.5 ms | 602 kB |
| dagri_downstream | gated | 10000 | 39996 | > 30 s | - | 487.9 ms | 6.3 MB |
| dagri_downstream | gated | 100000 | 399996 | skipped | - | 3.28 s | 61.5 MB |
| dagri_downstream | gated_fan | 100 | 99 | 14.1 ms | 518 kB | 843 µs | 25 kB |
| dagri_downstream | gated_fan | 1000 | 999 | 346.8 ms | 44.7 MB | 4.6 ms | 230 kB |
| dagri_downstream | gated_fan | 10000 | 9999 | 17.62 s | - | 90.1 ms | 2.5 MB |
| dagri_downstream | gated_fan | 100000 | 99999 | skipped | - | 1.55 s | 23.8 MB |
| dagri_incoming_edges | chain | 100 | 99 | 15.1 ms | 438 kB | 767 µs | 17 kB |
| dagri_incoming_edges | chain | 1000 | 999 | 283.6 ms | 37.4 MB | 5.3 ms | 157 kB |
| dagri_incoming_edges | chain | 10000 | 9999 | 15.86 s | - | 102.4 ms | 1.7 MB |
| dagri_incoming_edges | chain | 100000 | 99999 | skipped | - | 864.3 ms | 16.2 MB |
| dagri_incoming_edges | fan | 100 | 99 | 6.8 ms | 438 kB | 650 µs | 17 kB |
| dagri_incoming_edges | fan | 1000 | 999 | 243.7 ms | 37.4 MB | 4.6 ms | 157 kB |
| dagri_incoming_edges | fan | 10000 | 9999 | 17.95 s | - | 72.8 ms | 1.7 MB |
| dagri_incoming_edges | fan | 100000 | 99999 | skipped | - | 841.8 ms | 16.2 MB |
| dagri_incoming_edges | layered | 100 | 270 | 30.8 ms | 1.2 MB | 995 µs | 38 kB |
| dagri_incoming_edges | layered | 1000 | 2904 | 1.08 s | 113.2 MB | 25.5 ms | 385 kB |
| dagri_incoming_edges | layered | 10000 | 29700 | > 30 s | - | 258.3 ms | 3.9 MB |
| dagri_incoming_edges | layered | 100000 | 299052 | skipped | - | 1.17 s | 40.6 MB |
| dagri_incoming_edges | dense | 100 | 2175 | 281.8 ms | 13.2 MB | 13.1 ms | 271 kB |
| dagri_incoming_edges | dense | 1000 | 24675 | 10.55 s | - | 180.8 ms | 2.9 MB |
| dagri_incoming_edges | dense | 10000 | 249675 | skipped | - | 2.04 s | 29.3 MB |
| dagri_incoming_edges | parallel | 100 | 396 | 50.4 ms | 1.8 MB | 2.5 ms | 52 kB |
| dagri_incoming_edges | parallel | 1000 | 3996 | 1.69 s | 159.3 MB | 27.6 ms | 501 kB |
| dagri_incoming_edges | parallel | 10000 | 39996 | > 30 s | - | 328.4 ms | 5.3 MB |
| dagri_incoming_edges | parallel | 100000 | 399996 | skipped | - | 3.90 s | 51.4 MB |
| dagri_incoming_edges | gated | 100 | 396 | 80.0 ms | 3.0 MB | 3.5 ms | 62 kB |
| dagri_incoming_edges | gated | 1000 | 3996 | 1.47 s | 274.4 MB | 37.7 ms | 602 kB |
| dagri_incoming_edges | gated | 10000 | 39996 | > 30 s | - | 448.6 ms | 6.3 MB |
| dagri_incoming_edges | gated | 100000 | 399996 | skipped | - | 3.15 s | 61.5 MB |
| dagri_incoming_edges | gated_fan | 100 | 99 | 7.2 ms | 512 kB | 1.0 ms | 20 kB |
| dagri_incoming_edges | gated_fan | 1000 | 999 | 315.5 ms | 44.7 MB | 7.4 ms | 182 kB |
| dagri_incoming_edges | gated_fan | 10000 | 9999 | 18.55 s | - | 84.3 ms | 2.0 MB |
| dagri_incoming_edges | gated_fan | 100000 | 99999 | skipped | - | 1.01 s | 18.7 MB |
| dagri_outgoing_edges | chain | 100 | 99 | 13.6 ms | 438 kB | 682 µs | 17 kB |
| dagri_outgoing_edges | chain | 1000 | 999 | 250.8 ms | 37.4 MB | 5.8 ms | 157 kB |
| dagri_outgoing_edges | chain | 10000 | 9999 | 15.50 s | - | 107.6 ms | 1.7 MB |
| dagri_outgoing_edges | chain | 100000 | 99999 | skipped | - | 861.6 ms | 16.2 MB |
| dagri_outgoing_edges | fan | 100 | 99 | 7.5 ms | 440 kB | 731 µs | 19 kB |
| dagri_outgoing_edges | fan | 1000 | 999 | 145.3 ms | 37.5 MB | 3.2 ms | 177 kB |
| dagri_outgoing_edges | fan | 10000 | 9999 | 14.59 s | - | 63.6 ms | 1.9 MB |
| dagri_outgoing_edges | fan | 100000 | 99999 | skipped | - | 827.9 ms | 18.2 MB |
| dagri_outgoing_edges | layered | 100 | 270 | 35.0 ms | 1.2 MB | 1.0 ms | 38 kB |
| dagri_outgoing_edges | layered | 1000 | 2904 | 708.9 ms | 113.2 MB | 21.9 ms | 385 kB |
| dagri_outgoing_edges | layered | 10000 | 29700 | > 30 s | - | 281.5 ms | 3.9 MB |
| dagri_outgoing_edges | layered | 100000 | 299052 | skipped | - | 1.16 s | 40.6 MB |
| dagri_outgoing_edges | dense | 100 | 2175 | 338.7 ms | 13.2 MB | 10.5 ms | 272 kB |
| dagri_outgoing_edges | dense | 1000 | 24675 | 11.47 s | - | 291.6 ms | 2.9 MB |
| dagri_outgoing_edges | dense | 10000 | 249675 | skipped | - | 2.01 s | 29.3 MB |
| dagri_outgoing_edges | parallel | 100 | 396 | 40.6 ms | 1.8 MB | 2.5 ms | 52 kB |
| dagri_outgoing_edges | parallel | 1000 | 3996 | 1.81 s | 159.3 MB | 29.5 ms | 501 kB |
| dagri_outgoing_edges | parallel | 10000 | 39996 | > 30 s | - | 379.3 ms | 5.3 MB |
| dagri_outgoing_edges | parallel | 100000 | 399996 | skipped | - | 4.28 s | 51.4 MB |
| dagri_outgoing_edges | gated | 100 | 396 | 47.5 ms | 3.0 MB | 3.0 ms | 62 kB |
| dagri_outgoing_edges | gated | 1000 | 3996 | 1.30 s | 274.4 MB | 37.6 ms | 602 kB |
| dagri_outgoing_edges | gated | 10000 | 39996 | > 30 s | - | 471.7 ms | 6.3 MB |
| dagri_outgoing_edges | gated | 100000 | 399996 | skipped | - | 2.61 s | 61.5 MB |
| dagri_outgoing_edges | gated_fan | 100 | 99 | 9.3 ms | 515 kB | 1.0 ms | 22 kB |
| dagri_outgoing_edges | gated_fan | 1000 | 999 | 335.7 ms | 44.7 MB | 7.6 ms | 202 kB |
| dagri_outgoing_edges | gated_fan | 10000 | 9999 | 14.37 s | - | 83.1 ms | 2.2 MB |
| dagri_outgoing_edges | gated_fan | 100000 | 99999 | skipped | - | 936.7 ms | 20.7 MB |
| dagri_ancestors | chain | 100 | 99 | 35.1 ms | 955 kB | 1.3 ms | 47 kB |
| dagri_ancestors | chain | 1000 | 999 | 639.5 ms | 82.9 MB | 5.4 ms | 438 kB |
| dagri_ancestors | chain | 10000 | 9999 | > 30 s | - | 118.3 ms | 4.7 MB |
| dagri_ancestors | chain | 100000 | 99999 | skipped | - | 1.39 s | 45.2 MB |
| dagri_ancestors | fan | 100 | 99 | 25.2 ms | 1.1 MB | 1.3 ms | 46 kB |
| dagri_ancestors | fan | 1000 | 999 | 469.4 ms | 94.4 MB | 7.6 ms | 422 kB |
| dagri_ancestors | fan | 10000 | 9999 | > 30 s | - | 82.7 ms | 4.6 MB |
| dagri_ancestors | fan | 100000 | 99999 | skipped | - | 1.25 s | 43.6 MB |
| dagri_ancestors | layered | 100 | 270 | 62.8 ms | 2.7 MB | 2.6 ms | 103 kB |
| dagri_ancestors | layered | 1000 | 2904 | 4.39 s | 245.6 MB | 30.4 ms | 1.0 MB |
| dagri_ancestors | layered | 10000 | 29700 | > 30 s | - | 363.7 ms | 10.2 MB |
| dagri_ancestors | layered | 100000 | 299052 | skipped | - | 1.78 s | 108.1 MB |
| dagri_ancestors | dense | 100 | 2175 | 1.12 s | 63.4 MB | 16.7 ms | 700 kB |
| dagri_ancestors | dense | 1000 | 24675 | > 30 s | - | 500.4 ms | 7.4 MB |
| dagri_ancestors | dense | 10000 | 249675 | skipped | - | 3.14 s | 73.0 MB |
| dagri_ancestors | parallel | 100 | 396 | 139.2 ms | 3.7 MB | 3.6 ms | 125 kB |
| dagri_ancestors | parallel | 1000 | 3996 | 5.54 s | - | 37.1 ms | 1.2 MB |
| dagri_ancestors | parallel | 10000 | 39996 | skipped | - | 582.4 ms | 12.8 MB |
| dagri_ancestors | parallel | 100000 | 399996 | skipped | - | 6.47 s | - |
| dagri_ancestors | gated | 100 | 396 | 180.8 ms | 6.0 MB | 5.1 ms | 168 kB |
| dagri_ancestors | gated | 1000 | 3996 | 3.69 s | 556.7 MB | 64.4 ms | 1.6 MB |
| dagri_ancestors | gated | 10000 | 39996 | > 30 s | - | 1.02 s | 17.1 MB |
| dagri_ancestors | gated | 100000 | 399996 | skipped | - | 5.34 s | - |
| dagri_ancestors | gated_fan | 100 | 99 | 27.9 ms | 1.2 MB | 1.9 ms | 58 kB |
| dagri_ancestors | gated_fan | 1000 | 999 | 655.4 ms | 108.9 MB | 12.7 ms | 526 kB |
| dagri_ancestors | gated_fan | 10000 | 9999 | > 30 s | - | 148.2 ms | 5.7 MB |
| dagri_ancestors | gated_fan | 100000 | 99999 | skipped | - | 1.96 s | 54.2 MB |
| dagri_descendants | chain | 100 | 99 | 30.4 ms | 955 kB | 1.3 ms | 47 kB |
| dagri_descendants | chain | 1000 | 999 | 674.9 ms | 82.9 MB | 8.5 ms | 438 kB |
| dagri_descendants | chain | 10000 | 9999 | > 30 s | - | 192.2 ms | 4.7 MB |
| dagri_descendants | chain | 100000 | 99999 | skipped | - | 1.48 s | 45.2 MB |
| dagri_descendants | fan | 100 | 99 | 41.5 ms | 1.3 MB | 1.4 ms | 47 kB |
| dagri_descendants | fan | 1000 | 999 | 740.2 ms | 116.7 MB | 5.7 ms | 438 kB |
| dagri_descendants | fan | 10000 | 9999 | > 30 s | - | 95.7 ms | 4.7 MB |
| dagri_descendants | fan | 100000 | 99999 | skipped | - | 1.58 s | 45.2 MB |
| dagri_descendants | layered | 100 | 270 | 82.3 ms | 2.4 MB | 1.7 ms | 102 kB |
| dagri_descendants | layered | 1000 | 2904 | 2.89 s | 246.6 MB | 28.6 ms | 1.0 MB |
| dagri_descendants | layered | 10000 | 29700 | > 30 s | - | 339.5 ms | 10.3 MB |
| dagri_descendants | layered | 100000 | 299052 | skipped | - | 1.83 s | 108.2 MB |
| dagri_descendants | dense | 100 | 2175 | 1.23 s | 77.2 MB | 18.1 ms | 700 kB |
| dagri_descendants | dense | 1000 | 24675 | > 30 s | - | 595.5 ms | 7.4 MB |
| dagri_descendants | dense | 10000 | 249675 | skipped | - | 2.76 s | 73.0 MB |
| dagri_descendants | parallel | 100 | 396 | 92.5 ms | 3.7 MB | 3.5 ms | 125 kB |
| dagri_descendants | parallel | 1000 | 3996 | 5.38 s | - | 36.5 ms | 1.2 MB |
| dagri_descendants | parallel | 10000 | 39996 | skipped | - | 509.4 ms | 12.8 MB |
| dagri_descendants | parallel | 100000 | 399996 | skipped | - | 9.18 s | - |
| dagri_descendants | gated | 100 | 396 | 108.4 ms | 6.0 MB | 4.6 ms | 168 kB |
| dagri_descendants | gated | 1000 | 3996 | 3.55 s | 556.7 MB | 62.8 ms | 1.6 MB |
| dagri_descendants | gated | 10000 | 39996 | > 30 s | - | 700.0 ms | 17.1 MB |
| dagri_descendants | gated | 100000 | 399996 | skipped | - | 5.62 s | - |
| dagri_descendants | gated_fan | 100 | 99 | 21.0 ms | 1.5 MB | 1.7 ms | 60 kB |
| dagri_descendants | gated_fan | 1000 | 999 | 887.1 ms | 131.2 MB | 12.4 ms | 542 kB |
| dagri_descendants | gated_fan | 10000 | 9999 | > 30 s | - | 378.6 ms | 5.8 MB |
| dagri_descendants | gated_fan | 100000 | 99999 | skipped | - | 2.53 s | 55.8 MB |
| dagri_has_path | chain | 100 | 99 | 41.0 ms | 957 kB | 1.3 ms | 49 kB |
| dagri_has_path | chain | 1000 | 999 | 719.5 ms | 82.9 MB | 8.5 ms | 450 kB |
| dagri_has_path | chain | 10000 | 9999 | > 30 s | - | 302.1 ms | 4.8 MB |
| dagri_has_path | chain | 100000 | 99999 | skipped | - | 1.40 s | 46.4 MB |
| dagri_has_path | fan | 100 | 99 | 24.2 ms | 1.3 MB | 1.4 ms | 49 kB |
| dagri_has_path | fan | 1000 | 999 | 767.6 ms | 116.7 MB | 4.1 ms | 450 kB |
| dagri_has_path | fan | 10000 | 9999 | > 30 s | - | 86.0 ms | 4.8 MB |
| dagri_has_path | fan | 100000 | 99999 | skipped | - | 1.53 s | 46.4 MB |
| dagri_has_path | layered | 100 | 270 | 77.0 ms | 2.4 MB | 2.6 ms | 103 kB |
| dagri_has_path | layered | 1000 | 2904 | 1.83 s | 246.6 MB | 30.1 ms | 1.0 MB |
| dagri_has_path | layered | 10000 | 29700 | > 30 s | - | 330.6 ms | 10.4 MB |
| dagri_has_path | layered | 100000 | 299052 | skipped | - | 1.59 s | 109.4 MB |
| dagri_has_path | dense | 100 | 2175 | 846.7 ms | 77.2 MB | 14.8 ms | 701 kB |
| dagri_has_path | dense | 1000 | 24675 | > 30 s | - | 248.1 ms | 7.4 MB |
| dagri_has_path | dense | 10000 | 249675 | skipped | - | 2.62 s | 73.1 MB |
| dagri_has_path | parallel | 100 | 396 | 124.7 ms | 3.7 MB | 3.6 ms | 127 kB |
| dagri_has_path | parallel | 1000 | 3996 | 5.57 s | 326.5 MB | 37.7 ms | 1.2 MB |
| dagri_has_path | parallel | 10000 | 39996 | skipped | - | 577.0 ms | 12.9 MB |
| dagri_has_path | parallel | 100000 | 399996 | skipped | - | 5.55 s | - |
| dagri_has_path | gated | 100 | 396 | 104.8 ms | 6.0 MB | 3.2 ms | 169 kB |
| dagri_has_path | gated | 1000 | 3996 | 3.18 s | 556.7 MB | 65.2 ms | 1.6 MB |
| dagri_has_path | gated | 10000 | 39996 | > 30 s | - | 1.01 s | 17.3 MB |
| dagri_has_path | gated | 100000 | 399996 | skipped | - | 3.99 s | 166.4 MB |
| dagri_has_path | gated_fan | 100 | 99 | 32.1 ms | 1.5 MB | 1.9 ms | 61 kB |
| dagri_has_path | gated_fan | 1000 | 999 | 739.2 ms | 131.2 MB | 13.8 ms | 554 kB |
| dagri_has_path | gated_fan | 10000 | 9999 | > 30 s | - | 326.1 ms | 5.9 MB |
| dagri_has_path | gated_fan | 100000 | 99999 | skipped | - | 1.86 s | 57.0 MB |
| dagri_roots | chain | 100 | 99 | 10.1 ms | 445 kB | 767 µs | 24 kB |
| dagri_roots | chain | 1000 | 999 | 339.4 ms | 37.5 MB | 5.6 ms | 218 kB |
| dagri_roots | chain | 10000 | 9999 | 15.00 s | - | 126.1 ms | 2.5 MB |
| dagri_roots | chain | 100000 | 99999 | skipped | - | 749.6 ms | 23.2 MB |
| dagri_roots | fan | 100 | 99 | 10.4 ms | 445 kB | 752 µs | 24 kB |
| dagri_roots | fan | 1000 | 999 | 256.1 ms | 37.5 MB | 3.2 ms | 218 kB |
| dagri_roots | fan | 10000 | 9999 | 15.96 s | - | 63.4 ms | 2.5 MB |
| dagri_roots | fan | 100000 | 99999 | skipped | - | 1.52 s | 23.2 MB |
| dagri_roots | layered | 100 | 270 | 28.5 ms | 1.2 MB | 1.7 ms | 44 kB |
| dagri_roots | layered | 1000 | 2904 | 747.7 ms | 113.3 MB | 19.3 ms | 424 kB |
| dagri_roots | layered | 10000 | 29700 | > 30 s | - | 195.4 ms | 4.4 MB |
| dagri_roots | layered | 100000 | 299052 | skipped | - | 998.0 ms | 46.0 MB |
| dagri_roots | dense | 100 | 2175 | 359.8 ms | 13.2 MB | 9.1 ms | 260 kB |
| dagri_roots | dense | 1000 | 24675 | 8.47 s | - | 421.1 ms | 2.7 MB |
| dagri_roots | dense | 10000 | 249675 | skipped | - | 1.64 s | 26.3 MB |
| dagri_roots | parallel | 100 | 396 | 55.6 ms | 1.8 MB | 2.1 ms | 56 kB |
| dagri_roots | parallel | 1000 | 3996 | 1.09 s | 159.3 MB | 24.8 ms | 515 kB |
| dagri_roots | parallel | 10000 | 39996 | > 30 s | - | 348.2 ms | 5.8 MB |
| dagri_roots | parallel | 100000 | 399996 | skipped | - | 2.41 s | 54.4 MB |
| dagri_roots | gated | 100 | 396 | 59.2 ms | 3.0 MB | 1.3 ms | 65 kB |
| dagri_roots | gated | 1000 | 3996 | 2.06 s | 274.5 MB | 33.8 ms | 616 kB |
| dagri_roots | gated | 10000 | 39996 | > 30 s | - | 584.5 ms | 6.8 MB |
| dagri_roots | gated | 100000 | 399996 | skipped | - | 1.83 s | 64.4 MB |
| dagri_roots | gated_fan | 100 | 99 | 12.4 ms | 520 kB | 975 µs | 27 kB |
| dagri_roots | gated_fan | 1000 | 999 | 259.4 ms | 44.7 MB | 6.7 ms | 243 kB |
| dagri_roots | gated_fan | 10000 | 9999 | 14.23 s | - | 231.3 ms | 2.8 MB |
| dagri_roots | gated_fan | 100000 | 99999 | skipped | - | 885.1 ms | 25.7 MB |
| dagri_leaves | chain | 100 | 99 | 12.0 ms | 445 kB | 392 µs | 24 kB |
| dagri_leaves | chain | 1000 | 999 | 251.9 ms | 37.5 MB | 5.8 ms | 218 kB |
| dagri_leaves | chain | 10000 | 9999 | 17.90 s | - | 140.6 ms | 2.5 MB |
| dagri_leaves | chain | 100000 | 99999 | skipped | - | 1.25 s | 23.2 MB |
| dagri_leaves | fan | 100 | 99 | 13.2 ms | 441 kB | 411 µs | 20 kB |
| dagri_leaves | fan | 1000 | 999 | 246.2 ms | 37.5 MB | 4.7 ms | 185 kB |
| dagri_leaves | fan | 10000 | 9999 | 13.47 s | - | 55.7 ms | 2.1 MB |
| dagri_leaves | fan | 100000 | 99999 | skipped | - | 1.10 s | 19.5 MB |
| dagri_leaves | layered | 100 | 270 | 27.3 ms | 1.2 MB | 1.5 ms | 44 kB |
| dagri_leaves | layered | 1000 | 2904 | 606.8 ms | 113.3 MB | 16.2 ms | 424 kB |
| dagri_leaves | layered | 10000 | 29700 | > 30 s | - | 212.1 ms | 4.4 MB |
| dagri_leaves | layered | 100000 | 299052 | skipped | - | 1.07 s | 45.9 MB |
| dagri_leaves | dense | 100 | 2175 | 396.4 ms | 13.2 MB | 8.5 ms | 260 kB |
| dagri_leaves | dense | 1000 | 24675 | 5.81 s | - | 337.6 ms | 2.7 MB |
| dagri_leaves | dense | 10000 | 249675 | skipped | - | 1.74 s | 26.3 MB |
| dagri_leaves | parallel | 100 | 396 | 51.1 ms | 1.8 MB | 1.5 ms | 56 kB |
| dagri_leaves | parallel | 1000 | 3996 | 791.4 ms | 159.3 MB | 25.2 ms | 515 kB |
| dagri_leaves | parallel | 10000 | 39996 | > 30 s | - | 323.1 ms | 5.8 MB |
| dagri_leaves | parallel | 100000 | 399996 | skipped | - | 2.01 s | 54.4 MB |
| dagri_leaves | gated | 100 | 396 | 48.2 ms | 3.0 MB | 2.6 ms | 65 kB |
| dagri_leaves | gated | 1000 | 3996 | 1.31 s | 274.5 MB | 33.5 ms | 616 kB |
| dagri_leaves | gated | 10000 | 39996 | > 30 s | - | 408.3 ms | 6.8 MB |
| dagri_leaves | gated | 100000 | 399996 | skipped | - | 1.83 s | 64.4 MB |
| dagri_leaves | gated_fan | 100 | 99 | 7.5 ms | 516 kB | 923 µs | 23 kB |
| dagri_leaves | gated_fan | 1000 | 999 | 262.3 ms | 44.7 MB | 6.6 ms | 211 kB |
| dagri_leaves | gated_fan | 10000 | 9999 | 12.41 s | - | 131.5 ms | 2.3 MB |
| dagri_leaves | gated_fan | 100000 | 99999 | skipped | - | 837.3 ms | 22.0 MB |
| dagri_topo_order | chain | 100 | 99 | 39.9 ms | 1.1 MB | 1.2 ms | 56 kB |
| dagri_topo_order | chain | 1000 | 999 | 771.2 ms | 95.0 MB | 9.8 ms | 511 kB |
| dagri_topo_order | chain | 10000 | 9999 | > 30 s | - | 138.5 ms | 5.5 MB |
| dagri_topo_order | chain | 100000 | 99999 | skipped | - | 1.28 s | 52.7 MB |
| dagri_topo_order | fan | 100 | 99 | 22.5 ms | 1.4 MB | 739 µs | 56 kB |
| dagri_topo_order | fan | 1000 | 999 | 905.8 ms | 128.9 MB | 5.7 ms | 511 kB |
| dagri_topo_order | fan | 10000 | 9999 | > 30 s | - | 94.3 ms | 5.5 MB |
| dagri_topo_order | fan | 100000 | 99999 | skipped | - | 1.38 s | 52.7 MB |
| dagri_topo_order | layered | 100 | 270 | 112.2 ms | 2.9 MB | 2.7 ms | 116 kB |
| dagri_topo_order | layered | 1000 | 2904 | 2.07 s | 270.0 MB | 27.6 ms | 1.1 MB |
| dagri_topo_order | layered | 10000 | 29700 | > 30 s | - | 316.3 ms | 11.6 MB |
| dagri_topo_order | layered | 100000 | 299052 | skipped | - | 1.66 s | 121.3 MB |
| dagri_topo_order | dense | 100 | 2175 | 642.1 ms | 30.5 MB | 14.8 ms | 766 kB |
| dagri_topo_order | dense | 1000 | 24675 | 18.14 s | - | 416.1 ms | 8.2 MB |
| dagri_topo_order | dense | 10000 | 249675 | skipped | - | 2.74 s | 80.5 MB |
| dagri_topo_order | parallel | 100 | 396 | 149.8 ms | 3.9 MB | 1.9 ms | 134 kB |
| dagri_topo_order | parallel | 1000 | 3996 | 1.93 s | 338.6 MB | 37.4 ms | 1.3 MB |
| dagri_topo_order | parallel | 10000 | 39996 | > 30 s | - | 404.9 ms | 13.5 MB |
| dagri_topo_order | parallel | 100000 | 399996 | skipped | - | 5.11 s | - |
| dagri_topo_order | gated | 100 | 396 | 116.1 ms | 6.2 MB | 4.7 ms | 176 kB |
| dagri_topo_order | gated | 1000 | 3996 | 4.51 s | 568.9 MB | 58.9 ms | 1.7 MB |
| dagri_topo_order | gated | 10000 | 39996 | > 30 s | - | 684.7 ms | 17.9 MB |
| dagri_topo_order | gated | 100000 | 399996 | skipped | - | 3.58 s | 172.6 MB |
| dagri_topo_order | gated_fan | 100 | 99 | 45.3 ms | 1.6 MB | 1.6 ms | 68 kB |
| dagri_topo_order | gated_fan | 1000 | 999 | 913.1 ms | 143.3 MB | 13.1 ms | 615 kB |
| dagri_topo_order | gated_fan | 10000 | 9999 | > 30 s | - | 456.8 ms | 6.6 MB |
| dagri_topo_order | gated_fan | 100000 | 99999 | skipped | - | 1.85 s | 63.3 MB |
| dagri_topo_order_subset | chain | 100 | 99 | 35.7 ms | 939 kB | 1.4 ms | 62 kB |
| dagri_topo_order_subset | chain | 1000 | 999 | 652.8 ms | 80.0 MB | 9.6 ms | 558 kB |
| dagri_topo_order_subset | chain | 10000 | 9999 | > 30 s | - | 145.8 ms | 6.1 MB |
| dagri_topo_order_subset | chain | 100000 | 99999 | skipped | - | 1.51 s | 58.0 MB |
| dagri_topo_order_subset | fan | 100 | 99 | 28.8 ms | 1.2 MB | 1.3 ms | 62 kB |
| dagri_topo_order_subset | fan | 1000 | 999 | 775.7 ms | 105.2 MB | 4.4 ms | 558 kB |
| dagri_topo_order_subset | fan | 10000 | 9999 | > 30 s | - | 93.7 ms | 6.1 MB |
| dagri_topo_order_subset | fan | 100000 | 99999 | skipped | - | 1.23 s | 58.0 MB |
| dagri_topo_order_subset | layered | 100 | 270 | 93.8 ms | 2.6 MB | 2.6 ms | 122 kB |
| dagri_topo_order_subset | layered | 1000 | 2904 | 1.84 s | 237.6 MB | 26.2 ms | 1.2 MB |
| dagri_topo_order_subset | layered | 10000 | 29700 | > 30 s | - | 299.7 ms | 12.1 MB |
| dagri_topo_order_subset | layered | 100000 | 299052 | skipped | - | 2.18 s | 125.8 MB |
| dagri_topo_order_subset | dense | 100 | 2175 | 805.0 ms | 29.2 MB | 18.3 ms | 762 kB |
| dagri_topo_order_subset | dense | 1000 | 24675 | 18.06 s | - | 792.9 ms | 8.1 MB |
| dagri_topo_order_subset | dense | 10000 | 249675 | skipped | - | 3.17 s | 80.1 MB |
| dagri_topo_order_subset | parallel | 100 | 396 | 96.0 ms | 3.7 MB | 1.7 ms | 140 kB |
| dagri_topo_order_subset | parallel | 1000 | 3996 | 2.42 s | 323.6 MB | 39.0 ms | 1.3 MB |
| dagri_topo_order_subset | parallel | 10000 | 39996 | > 30 s | - | 449.2 ms | 14.2 MB |
| dagri_topo_order_subset | parallel | 100000 | 399996 | skipped | - | 3.58 s | 135.4 MB |
| dagri_topo_order_subset | gated | 100 | 396 | 152.1 ms | 6.0 MB | 4.8 ms | 182 kB |
| dagri_topo_order_subset | gated | 1000 | 3996 | 4.15 s | 553.8 MB | 59.2 ms | 1.7 MB |
| dagri_topo_order_subset | gated | 10000 | 39996 | > 30 s | - | 841.5 ms | 18.5 MB |
| dagri_topo_order_subset | gated | 100000 | 399996 | skipped | - | 3.57 s | 178.0 MB |
| dagri_topo_order_subset | gated_fan | 100 | 99 | 42.7 ms | 1.4 MB | 1.7 ms | 74 kB |
| dagri_topo_order_subset | gated_fan | 1000 | 999 | 728.7 ms | 119.7 MB | 14.0 ms | 663 kB |
| dagri_topo_order_subset | gated_fan | 10000 | 9999 | > 30 s | - | 333.5 ms | 7.2 MB |
| dagri_topo_order_subset | gated_fan | 100000 | 99999 | skipped | - | 1.93 s | 68.6 MB |
| dagri_topo_order_cycle | chain | 100 | 99 | 2.49 s | 27.8 MB | 7.9 ms | 79 kB |
| dagri_topo_order_cycle | chain | 1000 | 999 | > 30 s | - | 17.4 ms | 592 kB |
| dagri_topo_order_cycle | chain | 10000 | 9999 | skipped | - | 230.7 ms | 6.2 MB |
| dagri_topo_order_cycle | chain | 100000 | 99999 | skipped | - | 1.42 s | 59.1 MB |
| dagri_topo_order_cycle | fan | 100 | 99 | 63.8 ms | 1.5 MB | 5.4 ms | 79 kB |
| dagri_topo_order_cycle | fan | 1000 | 999 | 1.02 s | 123.4 MB | 13.5 ms | 588 kB |
| dagri_topo_order_cycle | fan | 10000 | 9999 | > 30 s | - | 109.4 ms | 6.1 MB |
| dagri_topo_order_cycle | fan | 100000 | 99999 | skipped | - | 1.52 s | 58.7 MB |
| dagri_topo_order_cycle | layered | 100 | 270 | 129.0 ms | 4.3 MB | 9.3 ms | 140 kB |
| dagri_topo_order_cycle | layered | 1000 | 2904 | 10.54 s | - | 34.0 ms | 1.2 MB |
| dagri_topo_order_cycle | layered | 10000 | 29700 | skipped | - | 355.8 ms | 12.3 MB |
| dagri_topo_order_cycle | layered | 100000 | 299052 | skipped | - | 1.90 s | 128.1 MB |
| dagri_topo_order_cycle | dense | 100 | 2175 | 987.1 ms | 33.9 MB | 22.6 ms | 798 kB |
| dagri_topo_order_cycle | dense | 1000 | 24675 | 25.28 s | - | 414.1 ms | 8.3 MB |
| dagri_topo_order_cycle | dense | 10000 | 249675 | skipped | - | 3.33 s | 82.1 MB |
| dagri_topo_order_cycle | parallel | 100 | 396 | 1.63 s | 30.5 MB | 9.8 ms | 160 kB |
| dagri_topo_order_cycle | parallel | 1000 | 3996 | > 30 s | - | 49.4 ms | 1.4 MB |
| dagri_topo_order_cycle | parallel | 10000 | 39996 | skipped | - | 460.2 ms | 14.4 MB |
| dagri_topo_order_cycle | parallel | 100000 | 399996 | skipped | - | 3.58 s | 138.9 MB |
| dagri_topo_order_cycle | gated | 100 | 396 | 1.67 s | 32.8 MB | 9.9 ms | 203 kB |
| dagri_topo_order_cycle | gated | 1000 | 3996 | > 30 s | - | 65.8 ms | 1.8 MB |
| dagri_topo_order_cycle | gated | 10000 | 39996 | skipped | - | 933.2 ms | 18.8 MB |
| dagri_topo_order_cycle | gated | 100000 | 399996 | skipped | - | 3.37 s | 181.4 MB |
| dagri_topo_order_cycle | gated_fan | 100 | 99 | 71.0 ms | 1.6 MB | 7.5 ms | 92 kB |
| dagri_topo_order_cycle | gated_fan | 1000 | 999 | 724.5 ms | 137.9 MB | 21.2 ms | 693 kB |
| dagri_topo_order_cycle | gated_fan | 10000 | 9999 | > 30 s | - | 356.3 ms | 7.2 MB |
| dagri_topo_order_cycle | gated_fan | 100000 | 99999 | skipped | - | 2.07 s | 69.3 MB |
| dagri_recompute_state | chain | 100 | 99 | 19.6 ms | 1.1 MB | 1.6 ms | 60 kB |
| dagri_recompute_state | chain | 1000 | 999 | 1.41 s | 95.1 MB | 13.9 ms | 552 kB |
| dagri_recompute_state | chain | 10000 | 9999 | > 30 s | - | 278.8 ms | 5.9 MB |
| dagri_recompute_state | chain | 100000 | 99999 | skipped | - | 1.78 s | 56.7 MB |
| dagri_recompute_state | fan | 100 | 99 | 30.6 ms | 1.4 MB | 1.5 ms | 60 kB |
| dagri_recompute_state | fan | 1000 | 999 | 1.18 s | 128.9 MB | 9.4 ms | 552 kB |
| dagri_recompute_state | fan | 10000 | 9999 | > 30 s | - | 133.3 ms | 5.9 MB |
| dagri_recompute_state | fan | 100000 | 99999 | skipped | - | 1.57 s | 56.7 MB |
| dagri_recompute_state | layered | 100 | 270 | 91.2 ms | 2.9 MB | 2.7 ms | 126 kB |
| dagri_recompute_state | layered | 1000 | 2904 | 2.08 s | 324.4 MB | 29.3 ms | 1.2 MB |
| dagri_recompute_state | layered | 10000 | 29700 | > 30 s | - | 460.3 ms | 12.5 MB |
| dagri_recompute_state | layered | 100000 | 299052 | skipped | - | 2.13 s | 131.0 MB |
| dagri_recompute_state | dense | 100 | 2175 | 653.1 ms | 35.5 MB | 19.1 ms | 830 kB |
| dagri_recompute_state | dense | 1000 | 24675 | 24.04 s | - | 269.7 ms | 8.9 MB |
| dagri_recompute_state | dense | 10000 | 249675 | skipped | - | 3.51 s | 87.7 MB |
| dagri_recompute_state | parallel | 100 | 396 | 113.7 ms | 3.9 MB | 1.8 ms | 147 kB |
| dagri_recompute_state | parallel | 1000 | 3996 | 3.59 s | 403.4 MB | 42.8 ms | 1.4 MB |
| dagri_recompute_state | parallel | 10000 | 39996 | > 30 s | - | 625.4 ms | 14.8 MB |
| dagri_recompute_state | parallel | 100000 | 399996 | skipped | - | 4.49 s | 142.6 MB |
| dagri_recompute_state | gated | 100 | 396 | 168.1 ms | 6.2 MB | 4.6 ms | 191 kB |
| dagri_recompute_state | gated | 1000 | 3996 | 5.52 s | - | 59.9 ms | 1.8 MB |
| dagri_recompute_state | gated | 10000 | 39996 | skipped | - | 759.2 ms | 19.3 MB |
| dagri_recompute_state | gated | 100000 | 399996 | skipped | - | 4.60 s | 186.6 MB |
| dagri_recompute_state | gated_fan | 100 | 99 | 35.5 ms | 1.6 MB | 1.8 ms | 73 kB |
| dagri_recompute_state | gated_fan | 1000 | 999 | 1.04 s | 143.3 MB | 17.9 ms | 660 kB |
| dagri_recompute_state | gated_fan | 10000 | 9999 | > 30 s | - | 840.9 ms | 7.0 MB |
| dagri_recompute_state | gated_fan | 100000 | 99999 | skipped | - | 2.59 s | 67.7 MB |
| dagri_eligible | chain | 100 | 99 | 11.0 ms | 435 kB | 687 µs | 14 kB |
| dagri_eligible | chain | 1000 | 999 | 531.8 ms | 37.4 MB | 6.5 ms | 129 kB |
| dagri_eligible | chain | 10000 | 9999 | 14.70 s | - | 107.0 ms | 1.4 MB |
| dagri_eligible | chain | 100000 | 99999 | skipped | - | 921.8 ms | 13.4 MB |
| dagri_eligible | fan | 100 | 99 | 8.6 ms | 435 kB | 365 µs | 14 kB |
| dagri_eligible | fan | 1000 | 999 | 219.3 ms | 37.4 MB | 3.0 ms | 129 kB |
| dagri_eligible | fan | 10000 | 9999 | 13.27 s | - | 99.3 ms | 1.4 MB |
| dagri_eligible | fan | 100000 | 99999 | skipped | - | 827.5 ms | 13.4 MB |
| dagri_eligible | layered | 100 | 270 | 23.3 ms | 1.2 MB | 1.2 ms | 29 kB |
| dagri_eligible | layered | 1000 | 2904 | 637.1 ms | 113.1 MB | 15.3 ms | 288 kB |
| dagri_eligible | layered | 10000 | 29700 | 27.60 s | - | 196.7 ms | 2.9 MB |
| dagri_eligible | layered | 100000 | 299052 | skipped | - | 775.4 ms | 30.7 MB |
| dagri_eligible | dense | 100 | 2175 | 236.8 ms | 13.1 MB | 4.9 ms | 193 kB |
| dagri_eligible | dense | 1000 | 24675 | 5.03 s | - | 134.2 ms | 2.1 MB |
| dagri_eligible | dense | 10000 | 249675 | skipped | - | 1.84 s | 20.4 MB |
| dagri_eligible | parallel | 100 | 396 | 47.6 ms | 1.8 MB | 872 µs | 39 kB |
| dagri_eligible | parallel | 1000 | 3996 | 1.04 s | 159.2 MB | 18.8 ms | 365 kB |
| dagri_eligible | parallel | 10000 | 39996 | > 30 s | - | 332.3 ms | 3.9 MB |
| dagri_eligible | parallel | 100000 | 399996 | skipped | - | 1.22 s | 37.8 MB |
| dagri_eligible | gated | 100 | 396 | 39.9 ms | 3.0 MB | 1.1 ms | 49 kB |
| dagri_eligible | gated | 1000 | 3996 | 1.57 s | 274.3 MB | 28.5 ms | 466 kB |
| dagri_eligible | gated | 10000 | 39996 | > 30 s | - | 293.7 ms | 4.9 MB |
| dagri_eligible | gated | 100000 | 399996 | skipped | - | 1.48 s | 47.9 MB |
| dagri_eligible | gated_fan | 100 | 99 | 16.4 ms | 509 kB | 762 µs | 17 kB |
| dagri_eligible | gated_fan | 1000 | 999 | 256.1 ms | 44.6 MB | 7.7 ms | 154 kB |
| dagri_eligible | gated_fan | 10000 | 9999 | 12.72 s | - | 163.7 ms | 1.7 MB |
| dagri_eligible | gated_fan | 100000 | 99999 | skipped | - | 1.10 s | 15.9 MB |
| dagri_blocked | chain | 100 | 99 | 19.2 ms | 438 kB | 690 µs | 17 kB |
| dagri_blocked | chain | 1000 | 999 | 307.9 ms | 37.4 MB | 7.4 ms | 158 kB |
| dagri_blocked | chain | 10000 | 9999 | 16.33 s | - | 109.3 ms | 1.7 MB |
| dagri_blocked | chain | 100000 | 99999 | skipped | - | 805.6 ms | 16.4 MB |
| dagri_blocked | fan | 100 | 99 | 11.8 ms | 438 kB | 396 µs | 17 kB |
| dagri_blocked | fan | 1000 | 999 | 284.4 ms | 37.4 MB | 3.3 ms | 158 kB |
| dagri_blocked | fan | 10000 | 9999 | 14.54 s | - | 180.1 ms | 1.7 MB |
| dagri_blocked | fan | 100000 | 99999 | skipped | - | 1.02 s | 16.4 MB |
| dagri_blocked | layered | 100 | 270 | 29.0 ms | 1.2 MB | 702 µs | 32 kB |
| dagri_blocked | layered | 1000 | 2904 | 632.3 ms | 113.2 MB | 14.6 ms | 318 kB |
| dagri_blocked | layered | 10000 | 29700 | 23.92 s | - | 210.0 ms | 3.2 MB |
| dagri_blocked | layered | 100000 | 299052 | skipped | - | 814.1 ms | 33.6 MB |
| dagri_blocked | dense | 100 | 2175 | 236.4 ms | 13.1 MB | 8.7 ms | 197 kB |
| dagri_blocked | dense | 1000 | 24675 | 5.09 s | - | 166.9 ms | 2.1 MB |
| dagri_blocked | dense | 10000 | 249675 | skipped | - | 1.71 s | 20.7 MB |
| dagri_blocked | parallel | 100 | 396 | 60.7 ms | 1.8 MB | 1.7 ms | 42 kB |
| dagri_blocked | parallel | 1000 | 3996 | 953.9 ms | 159.2 MB | 19.7 ms | 395 kB |
| dagri_blocked | parallel | 10000 | 39996 | > 30 s | - | 305.6 ms | 4.2 MB |
| dagri_blocked | parallel | 100000 | 399996 | skipped | - | 1.50 s | 40.7 MB |
| dagri_blocked | gated | 100 | 396 | 70.0 ms | 3.0 MB | 2.4 ms | 52 kB |
| dagri_blocked | gated | 1000 | 3996 | 1.51 s | 274.3 MB | 28.9 ms | 496 kB |
| dagri_blocked | gated | 10000 | 39996 | > 30 s | - | 314.7 ms | 5.2 MB |
| dagri_blocked | gated | 100000 | 399996 | skipped | - | 1.52 s | 50.8 MB |
| dagri_blocked | gated_fan | 100 | 99 | 15.9 ms | 513 kB | 906 µs | 20 kB |
| dagri_blocked | gated_fan | 1000 | 999 | 416.3 ms | 44.7 MB | 8.3 ms | 183 kB |
| dagri_blocked | gated_fan | 10000 | 9999 | 12.27 s | - | 105.7 ms | 2.0 MB |
| dagri_blocked | gated_fan | 100000 | 99999 | skipped | - | 1.28 s | 18.9 MB |
| dagri_terminal | chain | 100 | 99 | 74.0 ms | 1.6 MB | 1.0 ms | 53 kB |
| dagri_terminal | chain | 1000 | 999 | 1.08 s | 140.6 MB | 9.4 ms | 491 kB |
| dagri_terminal | chain | 10000 | 9999 | > 30 s | - | 148.0 ms | 5.3 MB |
| dagri_terminal | chain | 100000 | 99999 | skipped | - | 1.14 s | 50.7 MB |
| dagri_terminal | fan | 100 | 99 | 56.6 ms | 1.8 MB | 611 µs | 57 kB |
| dagri_terminal | fan | 1000 | 999 | 948.4 ms | 156.3 MB | 7.4 ms | 523 kB |
| dagri_terminal | fan | 10000 | 9999 | > 30 s | - | 231.0 ms | 5.7 MB |
| dagri_terminal | fan | 100000 | 99999 | skipped | - | 1.24 s | 54.1 MB |
| dagri_terminal | layered | 100 | 270 | 207.2 ms | 4.0 MB | 1.3 ms | 113 kB |
| dagri_terminal | layered | 1000 | 2904 | 2.77 s | 373.9 MB | 25.6 ms | 1.1 MB |
| dagri_terminal | layered | 10000 | 29700 | > 30 s | - | 403.3 ms | 11.2 MB |
| dagri_terminal | layered | 100000 | 299052 | skipped | - | 1.56 s | 117.9 MB |
| dagri_terminal | dense | 100 | 2175 | 1.46 s | 42.0 MB | 18.5 ms | 747 kB |
| dagri_terminal | dense | 1000 | 24675 | 25.51 s | - | 498.8 ms | 8.0 MB |
| dagri_terminal | dense | 10000 | 249675 | skipped | - | 7.25 s | - |
| dagri_terminal | parallel | 100 | 396 | 134.2 ms | 5.8 MB | 3.1 ms | 132 kB |
| dagri_terminal | parallel | 1000 | 3996 | 3.33 s | 505.9 MB | 34.2 ms | 1.2 MB |
| dagri_terminal | parallel | 10000 | 39996 | > 30 s | - | 498.2 ms | 13.3 MB |
| dagri_terminal | parallel | 100000 | 399996 | skipped | - | 2.29 s | 128.1 MB |
| dagri_terminal | gated | 100 | 396 | 253.6 ms | 9.2 MB | 4.9 ms | 174 kB |
| dagri_terminal | gated | 1000 | 3996 | 6.77 s | - | 62.5 ms | 1.7 MB |
| dagri_terminal | gated | 10000 | 39996 | skipped | - | 690.4 ms | 17.7 MB |
| dagri_terminal | gated | 100000 | 399996 | skipped | - | 3.41 s | 170.6 MB |
| dagri_terminal | gated_fan | 100 | 99 | 64.2 ms | 2.0 MB | 1.0 ms | 70 kB |
| dagri_terminal | gated_fan | 1000 | 999 | 2.70 s | 178.0 MB | 15.7 ms | 627 kB |
| dagri_terminal | gated_fan | 10000 | 9999 | > 30 s | - | 197.4 ms | 6.8 MB |
| dagri_terminal | gated_fan | 100000 | 99999 | skipped | - | 2.03 s | 64.7 MB |
| dagri_terminal_targets | chain | 100 | 99 | 59.2 ms | 2.4 MB | 1.3 ms | 62 kB |
| dagri_terminal_targets | chain | 1000 | 999 | 2.01 s | 221.1 MB | 11.3 ms | 568 kB |
| dagri_terminal_targets | chain | 10000 | 9999 | > 30 s | - | 135.2 ms | 6.2 MB |
| dagri_terminal_targets | chain | 100000 | 99999 | skipped | - | 1.35 s | 59.0 MB |
| dagri_terminal_targets | fan | 100 | 99 | 37.9 ms | 1.5 MB | 1.1 ms | 57 kB |
| dagri_terminal_targets | fan | 1000 | 999 | 847.3 ms | 131.9 MB | 7.5 ms | 519 kB |
| dagri_terminal_targets | fan | 10000 | 9999 | > 30 s | - | 312.4 ms | 5.7 MB |
| dagri_terminal_targets | fan | 100000 | 99999 | skipped | - | 1.27 s | 54.2 MB |
| dagri_terminal_targets | layered | 100 | 270 | 142.8 ms | 6.3 MB | 1.6 ms | 121 kB |
| dagri_terminal_targets | layered | 1000 | 2904 | 4.81 s | 561.3 MB | 30.9 ms | 1.2 MB |
| dagri_terminal_targets | layered | 10000 | 29700 | > 30 s | - | 689.9 ms | 12.1 MB |
| dagri_terminal_targets | layered | 100000 | 299052 | skipped | - | 1.64 s | 125.6 MB |
| dagri_terminal_targets | dense | 100 | 2175 | 3.16 s | 379.1 MB | 21.3 ms | 756 kB |
| dagri_terminal_targets | dense | 1000 | 24675 | > 30 s | - | 584.0 ms | 8.0 MB |
| dagri_terminal_targets | dense | 10000 | 249675 | skipped | - | 2.41 s | 79.0 MB |
| dagri_terminal_targets | parallel | 100 | 396 | 177.4 ms | 6.6 MB | 3.4 ms | 140 kB |
| dagri_terminal_targets | parallel | 1000 | 3996 | 5.81 s | 586.4 MB | 34.2 ms | 1.3 MB |
| dagri_terminal_targets | parallel | 10000 | 39996 | skipped | - | 450.1 ms | 14.3 MB |
| dagri_terminal_targets | parallel | 100000 | 399996 | skipped | - | 2.34 s | 136.4 MB |
| dagri_terminal_targets | gated | 100 | 396 | 264.7 ms | 10.1 MB | 3.8 ms | 183 kB |
| dagri_terminal_targets | gated | 1000 | 3996 | 5.42 s | 931.8 MB | 59.1 ms | 1.7 MB |
| dagri_terminal_targets | gated | 10000 | 39996 | skipped | - | 707.3 ms | 18.6 MB |
| dagri_terminal_targets | gated | 100000 | 399996 | skipped | - | 3.38 s | 179.0 MB |
| dagri_terminal_targets | gated_fan | 100 | 99 | 43.1 ms | 1.7 MB | 1.1 ms | 70 kB |
| dagri_terminal_targets | gated_fan | 1000 | 999 | 725.3 ms | 153.6 MB | 15.4 ms | 624 kB |
| dagri_terminal_targets | gated_fan | 10000 | 9999 | > 30 s | - | 263.4 ms | 6.8 MB |
| dagri_terminal_targets | gated_fan | 100000 | 99999 | skipped | - | 1.97 s | 64.8 MB |
| dagri_plan | chain | 100 | 99 | 175.8 ms | 7.0 MB | 4.9 ms | 136 kB |
| dagri_plan | chain | 1000 | 999 | 29.86 s | - | 60.5 ms | 1.2 MB |
| dagri_plan | chain | 10000 | 9999 | skipped | - | 887.2 ms | 13.4 MB |
| dagri_plan | chain | 100000 | 99999 | skipped | - | 8.09 s | - |
| dagri_plan | fan | 100 | 99 | 116.0 ms | 4.6 MB | 5.2 ms | 133 kB |
| dagri_plan | fan | 1000 | 999 | 2.49 s | 395.6 MB | 38.7 ms | 1.2 MB |
| dagri_plan | fan | 10000 | 9999 | > 30 s | - | 1.47 s | 13.2 MB |
| dagri_plan | fan | 100000 | 99999 | skipped | - | 8.07 s | - |
| dagri_plan | layered | 100 | 270 | 320.4 ms | 17.0 MB | 5.7 ms | 214 kB |
| dagri_plan | layered | 1000 | 2904 | > 30 s | - | 69.4 ms | 2.1 MB |
| dagri_plan | layered | 10000 | 29700 | skipped | - | 1.14 s | 21.4 MB |
| dagri_plan | layered | 100000 | 299052 | skipped | - | 5.44 s | - |
| dagri_plan | dense | 100 | 2175 | 7.89 s | - | 29.9 ms | 1.1 MB |
| dagri_plan | dense | 1000 | 24675 | skipped | - | 568.1 ms | 11.5 MB |
| dagri_plan | dense | 10000 | 249675 | skipped | - | 3.50 s | 114.3 MB |
| dagri_plan | parallel | 100 | 396 | 680.8 ms | 16.7 MB | 7.7 ms | 230 kB |
| dagri_plan | parallel | 1000 | 3996 | 27.94 s | - | 79.6 ms | 2.1 MB |
| dagri_plan | parallel | 10000 | 39996 | skipped | - | 1.11 s | 23.1 MB |
| dagri_plan | parallel | 100000 | 399996 | skipped | - | 5.14 s | - |
| dagri_plan | gated | 100 | 396 | 647.9 ms | 25.1 MB | 6.7 ms | 292 kB |
| dagri_plan | gated | 1000 | 3996 | 21.84 s | - | 111.9 ms | 2.7 MB |
| dagri_plan | gated | 10000 | 39996 | skipped | - | 1.76 s | 29.4 MB |
| dagri_plan | gated | 100000 | 399996 | skipped | - | 6.90 s | - |
| dagri_plan | gated_fan | 100 | 99 | 162.4 ms | 5.1 MB | 3.9 ms | 156 kB |
| dagri_plan | gated_fan | 1000 | 999 | 6.10 s | 450.8 MB | 61.5 ms | 1.4 MB |
| dagri_plan | gated_fan | 10000 | 9999 | skipped | - | 1.85 s | 15.0 MB |
| dagri_plan | gated_fan | 100000 | 99999 | skipped | - | 9.23 s | - |
| dagri_plan_targets_holds | chain | 100 | 99 | 263.0 ms | 8.2 MB | 3.6 ms | 162 kB |
| dagri_plan_targets_holds | chain | 1000 | 999 | 22.89 s | - | 64.5 ms | 1.5 MB |
| dagri_plan_targets_holds | chain | 10000 | 9999 | skipped | - | 971.6 ms | 16.0 MB |
| dagri_plan_targets_holds | chain | 100000 | 99999 | skipped | - | 8.59 s | - |
| dagri_plan_targets_holds | fan | 100 | 99 | 119.4 ms | 3.6 MB | 2.7 ms | 106 kB |
| dagri_plan_targets_holds | fan | 1000 | 999 | 3.91 s | 316.1 MB | 16.7 ms | 964 kB |
| dagri_plan_targets_holds | fan | 10000 | 9999 | > 30 s | - | 307.4 ms | 10.6 MB |
| dagri_plan_targets_holds | fan | 100000 | 99999 | skipped | - | 3.02 s | 100.5 MB |
| dagri_plan_targets_holds | layered | 100 | 270 | 585.8 ms | 19.3 MB | 4.4 ms | 238 kB |
| dagri_plan_targets_holds | layered | 1000 | 2904 | > 30 s | - | 69.1 ms | 2.2 MB |
| dagri_plan_targets_holds | layered | 10000 | 29700 | skipped | - | 2.77 s | 23.7 MB |
| dagri_plan_targets_holds | layered | 100000 | 299052 | skipped | - | 4.92 s | 239.2 MB |
| dagri_plan_targets_holds | dense | 100 | 2175 | 7.65 s | - | 29.5 ms | 1.1 MB |
| dagri_plan_targets_holds | dense | 1000 | 24675 | skipped | - | 508.8 ms | 11.7 MB |
| dagri_plan_targets_holds | dense | 10000 | 249675 | skipped | - | 3.15 s | 115.5 MB |
| dagri_plan_targets_holds | parallel | 100 | 396 | 576.1 ms | 18.0 MB | 4.5 ms | 256 kB |
| dagri_plan_targets_holds | parallel | 1000 | 3996 | 23.46 s | - | 79.1 ms | 2.4 MB |
| dagri_plan_targets_holds | parallel | 10000 | 39996 | skipped | - | 1.07 s | 25.7 MB |
| dagri_plan_targets_holds | parallel | 100000 | 399996 | skipped | - | 6.52 s | - |
| dagri_plan_targets_holds | gated | 100 | 396 | 719.8 ms | 26.3 MB | 11.3 ms | 319 kB |
| dagri_plan_targets_holds | gated | 1000 | 3996 | 18.93 s | - | 111.0 ms | 3.0 MB |
| dagri_plan_targets_holds | gated | 10000 | 39996 | skipped | - | 2.07 s | 32.0 MB |
| dagri_plan_targets_holds | gated | 100000 | 399996 | skipped | - | 7.82 s | - |
| dagri_plan_targets_holds | gated_fan | 100 | 99 | 169.5 ms | 4.2 MB | 3.9 ms | 125 kB |
| dagri_plan_targets_holds | gated_fan | 1000 | 999 | 2.80 s | 366.7 MB | 33.1 ms | 1.1 MB |
| dagri_plan_targets_holds | gated_fan | 10000 | 9999 | > 30 s | - | 811.3 ms | 12.3 MB |
| dagri_plan_targets_holds | gated_fan | 100000 | 99999 | skipped | - | 5.85 s | - |
| dagri_order_edges | chain | 100 | 99 | 593 µs | 3 kB | 330 µs | 3 kB |
| dagri_order_edges | chain | 1000 | 999 | 5.2 ms | 28 kB | 4.3 ms | 28 kB |
| dagri_order_edges | chain | 10000 | 9999 | 61.8 ms | 280 kB | 77.1 ms | 280 kB |
| dagri_order_edges | chain | 100000 | 99999 | 572.6 ms | 2.8 MB | 830.3 ms | 2.8 MB |
| dagri_order_edges | fan | 100 | 99 | 318 µs | 3 kB | 311 µs | 3 kB |
| dagri_order_edges | fan | 1000 | 999 | 9.3 ms | 28 kB | 3.6 ms | 28 kB |
| dagri_order_edges | fan | 10000 | 9999 | 60.2 ms | 280 kB | 126.8 ms | 280 kB |
| dagri_order_edges | fan | 100000 | 99999 | 758.8 ms | 2.8 MB | 729.6 ms | 2.8 MB |
| dagri_order_edges | layered | 100 | 270 | 988 µs | 8 kB | 484 µs | 8 kB |
| dagri_order_edges | layered | 1000 | 2904 | 22.5 ms | 82 kB | 13.7 ms | 82 kB |
| dagri_order_edges | layered | 10000 | 29700 | 114.3 ms | 832 kB | 254.5 ms | 832 kB |
| dagri_order_edges | layered | 100000 | 299052 | 1.25 s | 8.4 MB | 1.22 s | 8.4 MB |
| dagri_order_edges | dense | 100 | 2175 | 15.5 ms | 61 kB | 10.5 ms | 61 kB |
| dagri_order_edges | dense | 1000 | 24675 | 166.9 ms | 691 kB | 285.8 ms | 691 kB |
| dagri_order_edges | dense | 10000 | 249675 | 2.98 s | 7.0 MB | 1.78 s | 7.0 MB |
| dagri_order_edges | parallel | 100 | 396 | 1.7 ms | 11 kB | 758 µs | 11 kB |
| dagri_order_edges | parallel | 1000 | 3996 | 30.6 ms | 112 kB | 21.1 ms | 112 kB |
| dagri_order_edges | parallel | 10000 | 39996 | 296.4 ms | 1.1 MB | 313.4 ms | 1.1 MB |
| dagri_order_edges | parallel | 100000 | 399996 | 2.32 s | 11.2 MB | 1.79 s | 11.2 MB |
| dagri_order_edges | gated | 100 | 396 | 4.2 ms | 11 kB | 1.4 ms | 11 kB |
| dagri_order_edges | gated | 1000 | 3996 | 21.7 ms | 112 kB | 11.7 ms | 112 kB |
| dagri_order_edges | gated | 10000 | 39996 | 205.6 ms | 1.1 MB | 439.5 ms | 1.1 MB |
| dagri_order_edges | gated | 100000 | 399996 | 2.18 s | 11.2 MB | 1.64 s | 11.2 MB |
| dagri_order_edges | gated_fan | 100 | 99 | 393 µs | 3 kB | 339 µs | 3 kB |
| dagri_order_edges | gated_fan | 1000 | 999 | 5.4 ms | 28 kB | 4.2 ms | 28 kB |
| dagri_order_edges | gated_fan | 10000 | 9999 | 61.2 ms | 280 kB | 78.3 ms | 280 kB |
| dagri_order_edges | gated_fan | 100000 | 99999 | 776.3 ms | 2.8 MB | 764.9 ms | 2.8 MB |
| dagri_edge_ids | chain | 100 | 99 | 153 µs | 4 kB | 74 µs | 4 kB |
| dagri_edge_ids | chain | 1000 | 999 | 3.1 ms | 36 kB | 1.6 ms | 36 kB |
| dagri_edge_ids | chain | 10000 | 9999 | 26.9 ms | 411 kB | 28.6 ms | 411 kB |
| dagri_edge_ids | chain | 100000 | 99999 | 414.3 ms | 3.8 MB | 559.8 ms | 3.8 MB |
| dagri_edge_ids | fan | 100 | 99 | 146 µs | 4 kB | 142 µs | 4 kB |
| dagri_edge_ids | fan | 1000 | 999 | 2.1 ms | 36 kB | 1.7 ms | 36 kB |
| dagri_edge_ids | fan | 10000 | 9999 | 27.5 ms | 411 kB | 63.2 ms | 411 kB |
| dagri_edge_ids | fan | 100000 | 99999 | 354.9 ms | 3.8 MB | 449.8 ms | 3.8 MB |
| dagri_edge_ids | layered | 100 | 270 | 427 µs | 12 kB | 224 µs | 12 kB |
| dagri_edge_ids | layered | 1000 | 2904 | 9.9 ms | 114 kB | 6.9 ms | 114 kB |
| dagri_edge_ids | layered | 10000 | 29700 | 73.2 ms | 1.1 MB | 149.2 ms | 1.1 MB |
| dagri_edge_ids | layered | 100000 | 299052 | 790.6 ms | 12.6 MB | 740.5 ms | 12.6 MB |
| dagri_edge_ids | dense | 100 | 2175 | 6.3 ms | 94 kB | 5.3 ms | 94 kB |
| dagri_edge_ids | dense | 1000 | 24675 | 103.9 ms | 953 kB | 128.4 ms | 953 kB |
| dagri_edge_ids | dense | 10000 | 249675 | 1.60 s | 9.1 MB | 846.3 ms | 9.1 MB |
| dagri_edge_ids | parallel | 100 | 396 | 631 µs | 15 kB | 637 µs | 15 kB |
| dagri_edge_ids | parallel | 1000 | 3996 | 16.6 ms | 145 kB | 9.9 ms | 145 kB |
| dagri_edge_ids | parallel | 10000 | 39996 | 138.0 ms | 1.6 MB | 165.9 ms | 1.6 MB |
| dagri_edge_ids | parallel | 100000 | 399996 | 1.47 s | 15.4 MB | 1.10 s | 15.4 MB |
| dagri_edge_ids | gated | 100 | 396 | 781 µs | 15 kB | 616 µs | 15 kB |
| dagri_edge_ids | gated | 1000 | 3996 | 10.2 ms | 145 kB | 9.7 ms | 145 kB |
| dagri_edge_ids | gated | 10000 | 39996 | 95.9 ms | 1.6 MB | 255.9 ms | 1.6 MB |
| dagri_edge_ids | gated | 100000 | 399996 | 1.32 s | 15.4 MB | 1.01 s | 15.4 MB |
| dagri_edge_ids | gated_fan | 100 | 99 | 160 µs | 4 kB | 135 µs | 4 kB |
| dagri_edge_ids | gated_fan | 1000 | 999 | 3.5 ms | 36 kB | 1.8 ms | 36 kB |
| dagri_edge_ids | gated_fan | 10000 | 9999 | 27.5 ms | 411 kB | 35.7 ms | 411 kB |
| dagri_edge_ids | gated_fan | 100000 | 99999 | 433.8 ms | 3.8 MB | 443.3 ms | 3.8 MB |
| dagri_graph_diff | chain | 100 | 99 | 23.2 ms | 934 kB | 3.2 ms | 114 kB |
| dagri_graph_diff | chain | 1000 | 999 | 440.0 ms | 75.4 MB | 23.6 ms | 1.1 MB |
| dagri_graph_diff | chain | 10000 | 9999 | > 30 s | - | 399.6 ms | 12.0 MB |
| dagri_graph_diff | chain | 100000 | 99999 | skipped | - | 5.14 s | 112.1 MB |
| dagri_graph_diff | fan | 100 | 99 | 30.0 ms | 934 kB | 1.7 ms | 114 kB |
| dagri_graph_diff | fan | 1000 | 999 | 1.36 s | 75.4 MB | 19.6 ms | 1.1 MB |
| dagri_graph_diff | fan | 10000 | 9999 | > 30 s | - | 356.4 ms | 12.0 MB |
| dagri_graph_diff | fan | 100000 | 99999 | skipped | - | 4.35 s | 112.1 MB |
| dagri_graph_diff | layered | 100 | 270 | 80.7 ms | 2.6 MB | 5.3 ms | 249 kB |
| dagri_graph_diff | layered | 1000 | 2904 | 1.68 s | 227.7 MB | 41.9 ms | 2.4 MB |
| dagri_graph_diff | layered | 10000 | 29700 | > 30 s | - | 1.23 s | 23.9 MB |
| dagri_graph_diff | layered | 100000 | 299052 | skipped | - | 5.31 s | - |
| dagri_graph_diff | dense | 100 | 2175 | 1.35 s | 27.3 MB | 47.6 ms | 1.6 MB |
| dagri_graph_diff | dense | 1000 | 24675 | 23.34 s | - | 822.6 ms | 16.9 MB |
| dagri_graph_diff | dense | 10000 | 249675 | skipped | - | 6.01 s | - |
| dagri_graph_diff | parallel | 100 | 396 | 140.7 ms | 3.8 MB | 4.6 ms | 318 kB |
| dagri_graph_diff | parallel | 1000 | 3996 | 2.50 s | 320.1 MB | 74.4 ms | 2.9 MB |
| dagri_graph_diff | parallel | 10000 | 39996 | > 30 s | - | 1.03 s | 32.9 MB |
| dagri_graph_diff | parallel | 100000 | 399996 | skipped | - | 6.83 s | - |
| dagri_graph_diff | gated | 100 | 396 | 152.0 ms | 6.2 MB | 9.0 ms | 473 kB |
| dagri_graph_diff | gated | 1000 | 3996 | 2.52 s | 551.2 MB | 106.8 ms | 4.4 MB |
| dagri_graph_diff | gated | 10000 | 39996 | > 30 s | - | 2.72 s | 50.0 MB |
| dagri_graph_diff | gated | 100000 | 399996 | skipped | - | 8.00 s | - |
| dagri_graph_diff | gated_fan | 100 | 99 | 29.8 ms | 1.1 MB | 3.5 ms | 161 kB |
| dagri_graph_diff | gated_fan | 1000 | 999 | 650.4 ms | 90.1 MB | 32.0 ms | 1.4 MB |
| dagri_graph_diff | gated_fan | 10000 | 9999 | 29.55 s | - | 1.18 s | 16.2 MB |
| dagri_graph_diff | gated_fan | 100000 | 99999 | skipped | - | 5.58 s | - |
| dagri_graph_diff_values | chain | 100 | 99 | 42.8 ms | 934 kB | 1.9 ms | 115 kB |
| dagri_graph_diff_values | chain | 1000 | 999 | 581.4 ms | 75.4 MB | 23.2 ms | 1.1 MB |
| dagri_graph_diff_values | chain | 10000 | 9999 | > 30 s | - | 399.0 ms | 12.1 MB |
| dagri_graph_diff_values | chain | 100000 | 99999 | skipped | - | 5.62 s | - |
| dagri_graph_diff_values | fan | 100 | 99 | 32.2 ms | 934 kB | 2.1 ms | 115 kB |
| dagri_graph_diff_values | fan | 1000 | 999 | 761.8 ms | 75.4 MB | 21.9 ms | 1.1 MB |
| dagri_graph_diff_values | fan | 10000 | 9999 | > 30 s | - | 322.9 ms | 12.1 MB |
| dagri_graph_diff_values | fan | 100000 | 99999 | skipped | - | 5.30 s | 113.3 MB |
| dagri_graph_diff_values | layered | 100 | 270 | 88.3 ms | 2.6 MB | 3.9 ms | 251 kB |
| dagri_graph_diff_values | layered | 1000 | 2904 | 1.38 s | 227.7 MB | 57.1 ms | 2.4 MB |
| dagri_graph_diff_values | layered | 10000 | 29700 | > 30 s | - | 950.1 ms | 24.0 MB |
| dagri_graph_diff_values | layered | 100000 | 299052 | skipped | - | 5.66 s | - |
| dagri_graph_diff_values | dense | 100 | 2175 | 1.48 s | 27.3 MB | 44.4 ms | 1.6 MB |
| dagri_graph_diff_values | dense | 1000 | 24675 | 26.03 s | - | 1.02 s | 16.9 MB |
| dagri_graph_diff_values | dense | 10000 | 249675 | skipped | - | 5.65 s | - |
| dagri_graph_diff_values | parallel | 100 | 396 | 127.1 ms | 3.8 MB | 7.3 ms | 320 kB |
| dagri_graph_diff_values | parallel | 1000 | 3996 | 2.08 s | 320.1 MB | 74.1 ms | 3.0 MB |
| dagri_graph_diff_values | parallel | 10000 | 39996 | > 30 s | - | 1.11 s | 33.0 MB |
| dagri_graph_diff_values | parallel | 100000 | 399996 | skipped | - | 6.93 s | - |
| dagri_graph_diff_values | gated | 100 | 396 | 225.0 ms | 6.2 MB | 9.3 ms | 475 kB |
| dagri_graph_diff_values | gated | 1000 | 3996 | 2.61 s | 551.2 MB | 99.3 ms | 4.4 MB |
| dagri_graph_diff_values | gated | 10000 | 39996 | > 30 s | - | 1.81 s | 50.1 MB |
| dagri_graph_diff_values | gated | 100000 | 399996 | skipped | - | 9.47 s | - |
| dagri_graph_diff_values | gated_fan | 100 | 99 | 33.9 ms | 1.1 MB | 1.9 ms | 162 kB |
| dagri_graph_diff_values | gated_fan | 1000 | 999 | 766.6 ms | 90.1 MB | 34.9 ms | 1.4 MB |
| dagri_graph_diff_values | gated_fan | 10000 | 9999 | > 30 s | - | 542.0 ms | 16.3 MB |
| dagri_graph_diff_values | gated_fan | 100000 | 99999 | skipped | - | 6.57 s | - |
| dagri_nodes_df | chain | 100 | 99 | 15.2 ms | 439 kB | 1.4 ms | 18 kB |
| dagri_nodes_df | chain | 1000 | 999 | 200.3 ms | 37.4 MB | 24.4 ms | 169 kB |
| dagri_nodes_df | chain | 10000 | 9999 | 18.98 s | - | 303.4 ms | 1.8 MB |
| dagri_nodes_df | chain | 100000 | 99999 | skipped | - | 7.93 s | - |
| dagri_nodes_df | fan | 100 | 99 | 10.5 ms | 439 kB | 2.5 ms | 18 kB |
| dagri_nodes_df | fan | 1000 | 999 | 326.7 ms | 37.4 MB | 24.8 ms | 169 kB |
| dagri_nodes_df | fan | 10000 | 9999 | 16.95 s | - | 378.0 ms | 1.8 MB |
| dagri_nodes_df | fan | 100000 | 99999 | skipped | - | 2.90 s | 17.4 MB |
| dagri_nodes_df | layered | 100 | 270 | 32.7 ms | 1.2 MB | 3.2 ms | 33 kB |
| dagri_nodes_df | layered | 1000 | 2904 | 417.6 ms | 113.2 MB | 30.2 ms | 328 kB |
| dagri_nodes_df | layered | 10000 | 29700 | 21.66 s | - | 487.1 ms | 3.3 MB |
| dagri_nodes_df | layered | 100000 | 299052 | skipped | - | 2.65 s | 34.7 MB |
| dagri_nodes_df | dense | 100 | 2175 | 441.0 ms | 13.1 MB | 12.4 ms | 197 kB |
| dagri_nodes_df | dense | 1000 | 24675 | 5.98 s | - | 246.4 ms | 2.1 MB |
| dagri_nodes_df | dense | 10000 | 249675 | skipped | - | 1.02 s | 20.8 MB |
| dagri_nodes_df | parallel | 100 | 396 | 63.7 ms | 1.8 MB | 2.2 ms | 43 kB |
| dagri_nodes_df | parallel | 1000 | 3996 | 920.3 ms | 159.2 MB | 29.7 ms | 405 kB |
| dagri_nodes_df | parallel | 10000 | 39996 | > 30 s | - | 472.9 ms | 4.3 MB |
| dagri_nodes_df | parallel | 100000 | 399996 | skipped | - | 2.57 s | 41.8 MB |
| dagri_nodes_df | gated | 100 | 396 | 54.3 ms | 3.0 MB | 2.5 ms | 53 kB |
| dagri_nodes_df | gated | 1000 | 3996 | 1.02 s | 274.3 MB | 42.7 ms | 506 kB |
| dagri_nodes_df | gated | 10000 | 39996 | > 30 s | - | 505.4 ms | 5.3 MB |
| dagri_nodes_df | gated | 100000 | 399996 | skipped | - | 3.24 s | 51.9 MB |
| dagri_nodes_df | gated_fan | 100 | 99 | 21.6 ms | 514 kB | 2.6 ms | 21 kB |
| dagri_nodes_df | gated_fan | 1000 | 999 | 296.6 ms | 44.7 MB | 29.6 ms | 194 kB |
| dagri_nodes_df | gated_fan | 10000 | 9999 | 12.26 s | - | 518.4 ms | 2.1 MB |
| dagri_nodes_df | gated_fan | 100000 | 99999 | skipped | - | 4.74 s | 19.9 MB |
| dagri_edges_df | chain | 100 | 99 | 11.1 ms | 437 kB | 2.1 ms | 16 kB |
| dagri_edges_df | chain | 1000 | 999 | 196.4 ms | 37.4 MB | 21.1 ms | 153 kB |
| dagri_edges_df | chain | 10000 | 9999 | 18.10 s | - | 288.4 ms | 1.7 MB |
| dagri_edges_df | chain | 100000 | 99999 | skipped | - | 1.93 s | 15.8 MB |
| dagri_edges_df | fan | 100 | 99 | 12.3 ms | 437 kB | 1.9 ms | 16 kB |
| dagri_edges_df | fan | 1000 | 999 | 404.4 ms | 37.4 MB | 18.4 ms | 153 kB |
| dagri_edges_df | fan | 10000 | 9999 | 17.25 s | - | 354.6 ms | 1.7 MB |
| dagri_edges_df | fan | 100000 | 99999 | skipped | - | 2.38 s | 15.8 MB |
| dagri_edges_df | layered | 100 | 270 | 39.6 ms | 1.2 MB | 3.0 ms | 38 kB |
| dagri_edges_df | layered | 1000 | 2904 | 648.0 ms | 113.2 MB | 53.1 ms | 388 kB |
| dagri_edges_df | layered | 10000 | 29700 | 18.66 s | - | 855.9 ms | 4.0 MB |
| dagri_edges_df | layered | 100000 | 299052 | skipped | - | 2.67 s | 41.0 MB |
| dagri_edges_df | dense | 100 | 2175 | 589.2 ms | 13.2 MB | 47.3 ms | 279 kB |
| dagri_edges_df | dense | 1000 | 24675 | 5.64 s | - | 969.7 ms | 3.0 MB |
| dagri_edges_df | dense | 10000 | 249675 | skipped | - | 2.82 s | 30.2 MB |
| dagri_edges_df | parallel | 100 | 396 | 47.0 ms | 1.8 MB | 6.1 ms | 53 kB |
| dagri_edges_df | parallel | 1000 | 3996 | 676.5 ms | 159.3 MB | 70.1 ms | 509 kB |
| dagri_edges_df | parallel | 10000 | 39996 | > 30 s | - | 1.32 s | 5.4 MB |
| dagri_edges_df | parallel | 100000 | 399996 | skipped | - | 5.19 s | 52.2 MB |
| dagri_edges_df | gated | 100 | 396 | 66.6 ms | 3.0 MB | 5.2 ms | 63 kB |
| dagri_edges_df | gated | 1000 | 3996 | 941.5 ms | 274.4 MB | 155.1 ms | 610 kB |
| dagri_edges_df | gated | 10000 | 39996 | > 30 s | - | 1.13 s | 6.4 MB |
| dagri_edges_df | gated | 100000 | 399996 | skipped | - | 6.07 s | - |
| dagri_edges_df | gated_fan | 100 | 99 | 13.4 ms | 512 kB | 2.2 ms | 19 kB |
| dagri_edges_df | gated_fan | 1000 | 999 | 242.0 ms | 44.7 MB | 20.9 ms | 178 kB |
| dagri_edges_df | gated_fan | 10000 | 9999 | 16.71 s | - | 337.7 ms | 1.9 MB |
| dagri_edges_df | gated_fan | 100000 | 99999 | skipped | - | 7.42 s | - |
| dagri_gates_df | chain | 100 | 99 | 12.8 ms | 433 kB | 553 µs | 12 kB |
| dagri_gates_df | chain | 1000 | 999 | 246.5 ms | 37.4 MB | 6.3 ms | 116 kB |
| dagri_gates_df | chain | 10000 | 9999 | 19.87 s | - | 65.7 ms | 1.3 MB |
| dagri_gates_df | chain | 100000 | 99999 | skipped | - | 585.1 ms | 12.1 MB |
| dagri_gates_df | fan | 100 | 99 | 10.2 ms | 433 kB | 1.0 ms | 12 kB |
| dagri_gates_df | fan | 1000 | 999 | 511.4 ms | 37.4 MB | 5.3 ms | 116 kB |
| dagri_gates_df | fan | 10000 | 9999 | 16.75 s | - | 115.2 ms | 1.3 MB |
| dagri_gates_df | fan | 100000 | 99999 | skipped | - | 820.6 ms | 12.1 MB |
| dagri_gates_df | layered | 100 | 270 | 40.4 ms | 1.2 MB | 1.2 ms | 29 kB |
| dagri_gates_df | layered | 1000 | 2904 | 564.9 ms | 113.1 MB | 15.7 ms | 281 kB |
| dagri_gates_df | layered | 10000 | 29700 | 19.49 s | - | 326.6 ms | 2.9 MB |
| dagri_gates_df | layered | 100000 | 299052 | skipped | - | 766.3 ms | 30.0 MB |
| dagri_gates_df | dense | 100 | 2175 | 319.0 ms | 13.1 MB | 12.3 ms | 199 kB |
| dagri_gates_df | dense | 1000 | 24675 | 5.74 s | - | 237.6 ms | 2.1 MB |
| dagri_gates_df | dense | 10000 | 249675 | skipped | - | 797.1 ms | 21.0 MB |
| dagri_gates_df | parallel | 100 | 396 | 34.0 ms | 1.8 MB | 2.3 ms | 38 kB |
| dagri_gates_df | parallel | 1000 | 3996 | 650.8 ms | 159.2 MB | 20.9 ms | 362 kB |
| dagri_gates_df | parallel | 10000 | 39996 | > 30 s | - | 430.7 ms | 3.9 MB |
| dagri_gates_df | parallel | 100000 | 399996 | skipped | - | 1.12 s | 37.5 MB |
| dagri_gates_df | gated | 100 | 396 | 98.1 ms | 3.0 MB | 6.3 ms | 60 kB |
| dagri_gates_df | gated | 1000 | 3996 | 876.6 ms | 274.4 MB | 213.5 ms | 578 kB |
| dagri_gates_df | gated | 10000 | 39996 | > 30 s | - | 889.8 ms | 6.1 MB |
| dagri_gates_df | gated | 100000 | 399996 | skipped | - | 5.02 s | - |
| dagri_gates_df | gated_fan | 100 | 99 | 16.4 ms | 511 kB | 1.8 ms | 19 kB |
| dagri_gates_df | gated_fan | 1000 | 999 | 165.3 ms | 44.7 MB | 17.6 ms | 170 kB |
| dagri_gates_df | gated_fan | 10000 | 9999 | 14.22 s | - | 291.3 ms | 1.8 MB |
| dagri_gates_df | gated_fan | 100000 | 99999 | skipped | - | 2.27 s | 17.5 MB |
| dagri_mermaid | chain | 100 | 99 | 56.7 ms | 809 kB | 3.9 ms | 52 kB |
| dagri_mermaid | chain | 1000 | 999 | 889.5 ms | 73.6 MB | 41.6 ms | 480 kB |
| dagri_mermaid | chain | 10000 | 9999 | > 30 s | - | 677.6 ms | 5.2 MB |
| dagri_mermaid | chain | 100000 | 99999 | skipped | - | 5.03 s | 61.3 MB |
| dagri_mermaid | fan | 100 | 99 | 56.8 ms | 809 kB | 2.3 ms | 52 kB |
| dagri_mermaid | fan | 1000 | 999 | 665.5 ms | 73.6 MB | 38.8 ms | 480 kB |
| dagri_mermaid | fan | 10000 | 9999 | > 30 s | - | 1.69 s | 5.2 MB |
| dagri_mermaid | fan | 100000 | 99999 | skipped | - | 7.00 s | - |
| dagri_mermaid | layered | 100 | 270 | 77.1 ms | 2.1 MB | 4.2 ms | 109 kB |
| dagri_mermaid | layered | 1000 | 2904 | 1.12 s | 209.8 MB | 126.4 ms | 1.1 MB |
| dagri_mermaid | layered | 10000 | 29700 | > 30 s | - | 1.39 s | 10.5 MB |
| dagri_mermaid | layered | 100000 | 299052 | skipped | - | 6.22 s | 134.3 MB |
| dagri_mermaid | dense | 100 | 2175 | 676.6 ms | 35.9 MB | 46.4 ms | 721 kB |
| dagri_mermaid | dense | 1000 | 24675 | > 30 s | - | 1.01 s | 7.4 MB |
| dagri_mermaid | dense | 10000 | 249675 | skipped | - | 4.18 s | 72.1 MB |
| dagri_mermaid | parallel | 100 | 396 | 81.4 ms | 3.3 MB | 7.9 ms | 139 kB |
| dagri_mermaid | parallel | 1000 | 3996 | 1.13 s | 303.6 MB | 100.3 ms | 1.3 MB |
| dagri_mermaid | parallel | 10000 | 39996 | > 30 s | - | 1.92 s | 14.5 MB |
| dagri_mermaid | parallel | 100000 | 399996 | skipped | - | 7.36 s | - |
| dagri_mermaid | gated | 100 | 396 | 156.9 ms | 4.6 MB | 31.1 ms | 161 kB |
| dagri_mermaid | gated | 1000 | 3996 | 2.16 s | 435.7 MB | 1.28 s | 1.5 MB |
| dagri_mermaid | gated | 10000 | 39996 | > 30 s | - | 5.07 s | 19.5 MB |
| dagri_mermaid | gated | 100000 | 399996 | skipped | - | skipped | - |
| dagri_mermaid | gated_fan | 100 | 99 | 50.8 ms | 900 kB | 6.8 ms | 59 kB |
| dagri_mermaid | gated_fan | 1000 | 999 | 565.8 ms | 82.0 MB | 109.8 ms | 533 kB |
| dagri_mermaid | gated_fan | 10000 | 9999 | > 30 s | - | 1.96 s | 5.7 MB |
| dagri_mermaid | gated_fan | 100000 | 99999 | skipped | - | 13.42 s | - |
| print_graph | chain | 100 | 99 | 1.1 ms | 2 kB | 398 µs | 2 kB |
| print_graph | chain | 1000 | 999 | 925 µs | 2 kB | 662 µs | 2 kB |
| print_graph | chain | 10000 | 9999 | 1.1 ms | 2 kB | 849 µs | 2 kB |
| print_graph | chain | 100000 | 99999 | 719 µs | 2 kB | 677 µs | 2 kB |
| print_graph | fan | 100 | 99 | 3.5 ms | 2 kB | 409 µs | 2 kB |
| print_graph | fan | 1000 | 999 | 744 µs | 2 kB | 637 µs | 2 kB |
| print_graph | fan | 10000 | 9999 | 1.1 ms | 2 kB | 1.5 ms | 2 kB |
| print_graph | fan | 100000 | 99999 | 656 µs | 2 kB | 701 µs | 2 kB |
| print_graph | layered | 100 | 270 | 757 µs | 2 kB | 446 µs | 2 kB |
| print_graph | layered | 1000 | 2904 | 811 µs | 2 kB | 1.9 ms | 2 kB |
| print_graph | layered | 10000 | 29700 | 526 µs | 2 kB | 683 µs | 2 kB |
| print_graph | layered | 100000 | 299052 | 382 µs | 2 kB | 343 µs | 2 kB |
| print_graph | dense | 100 | 2175 | 969 µs | 2 kB | 641 µs | 2 kB |
| print_graph | dense | 1000 | 24675 | 1.4 ms | 2 kB | 1.4 ms | 2 kB |
| print_graph | dense | 10000 | 249675 | 974 µs | 2 kB | 439 µs | 2 kB |
| print_graph | parallel | 100 | 396 | 945 µs | 2 kB | 693 µs | 2 kB |
| print_graph | parallel | 1000 | 3996 | 788 µs | 2 kB | 652 µs | 2 kB |
| print_graph | parallel | 10000 | 39996 | 824 µs | 2 kB | 2.4 ms | 2 kB |
| print_graph | parallel | 100000 | 399996 | 578 µs | 2 kB | 402 µs | 2 kB |
| print_graph | gated | 100 | 396 | 1.1 ms | 2 kB | 437 µs | 2 kB |
| print_graph | gated | 1000 | 3996 | 798 µs | 2 kB | 984 µs | 2 kB |
| print_graph | gated | 10000 | 39996 | 409 µs | 2 kB | 695 µs | 2 kB |
| print_graph | gated | 100000 | 399996 | 708 µs | 2 kB | 370 µs | 2 kB |
| print_graph | gated_fan | 100 | 99 | 795 µs | 2 kB | 512 µs | 2 kB |
| print_graph | gated_fan | 1000 | 999 | 1.3 ms | 2 kB | 933 µs | 2 kB |
| print_graph | gated_fan | 10000 | 9999 | 1.2 ms | 2 kB | 2.6 ms | 2 kB |
| print_graph | gated_fan | 100000 | 99999 | 1.0 ms | 2 kB | 622 µs | 2 kB |
| print_plan | chain | 100 | 99 | 233 µs | 0 B | 215 µs | 0 B |
| print_plan | chain | 1000 | 999 | 312 µs | 0 B | 240 µs | 0 B |
| print_plan | chain | 10000 | 9999 | 228 µs | 0 B | 187 µs | 0 B |
| print_plan | chain | 100000 | 99999 | 224 µs | 0 B | 205 µs | 0 B |
| print_plan | fan | 100 | 99 | 238 µs | 0 B | 117 µs | 0 B |
| print_plan | fan | 1000 | 999 | 209 µs | 0 B | 184 µs | 0 B |
| print_plan | fan | 10000 | 9999 | 165 µs | 0 B | 267 µs | 0 B |
| print_plan | fan | 100000 | 99999 | 220 µs | 0 B | 228 µs | 0 B |
| print_plan | layered | 100 | 270 | 231 µs | 0 B | 189 µs | 0 B |
| print_plan | layered | 1000 | 2904 | 275 µs | 0 B | 385 µs | 0 B |
| print_plan | layered | 10000 | 29700 | 138 µs | 0 B | 213 µs | 0 B |
| print_plan | layered | 100000 | 299052 | 100 µs | 0 B | 96 µs | 0 B |
| print_plan | dense | 100 | 2175 | 252 µs | 0 B | 205 µs | 0 B |
| print_plan | dense | 1000 | 24675 | 255 µs | 0 B | 232 µs | 0 B |
| print_plan | dense | 10000 | 249675 | 223 µs | 0 B | 124 µs | 0 B |
| print_plan | parallel | 100 | 396 | 220 µs | 0 B | 215 µs | 0 B |
| print_plan | parallel | 1000 | 3996 | 243 µs | 0 B | 184 µs | 0 B |
| print_plan | parallel | 10000 | 39996 | 178 µs | 0 B | 412 µs | 0 B |
| print_plan | parallel | 100000 | 399996 | 172 µs | 0 B | 144 µs | 0 B |
| print_plan | gated | 100 | 396 | 246 µs | 0 B | 115 µs | 0 B |
| print_plan | gated | 1000 | 3996 | 243 µs | 0 B | 251 µs | 0 B |
| print_plan | gated | 10000 | 39996 | 181 µs | 0 B | 192 µs | 0 B |
| print_plan | gated | 100000 | 399996 | 140 µs | 0 B | 101 µs | 0 B |
| print_plan | gated_fan | 100 | 99 | 221 µs | 0 B | 115 µs | 0 B |
| print_plan | gated_fan | 1000 | 999 | 210 µs | 0 B | 206 µs | 0 B |
| print_plan | gated_fan | 10000 | 9999 | 283 µs | 0 B | 196 µs | 0 B |
| print_plan | gated_fan | 100000 | 99999 | 230 µs | 0 B | 198 µs | 0 B |
| dagri_add_node | chain | 100 | 99 | 11.5 ms | 436 kB | 599 µs | 16 kB |
| dagri_add_node | chain | 1000 | 999 | 196.8 ms | 37.4 MB | 4.5 ms | 145 kB |
| dagri_add_node | chain | 10000 | 9999 | 20.74 s | - | 59.4 ms | 1.6 MB |
| dagri_add_node | chain | 100000 | 99999 | skipped | - | 487.7 ms | 15.1 MB |
| dagri_add_node | fan | 100 | 99 | 10.5 ms | 436 kB | 318 µs | 16 kB |
| dagri_add_node | fan | 1000 | 999 | 352.4 ms | 37.4 MB | 4.0 ms | 145 kB |
| dagri_add_node | fan | 10000 | 9999 | 16.00 s | - | 91.7 ms | 1.6 MB |
| dagri_add_node | fan | 100000 | 99999 | skipped | - | 979.5 ms | 15.1 MB |
| dagri_add_node | layered | 100 | 270 | 30.4 ms | 1.2 MB | 607 µs | 31 kB |
| dagri_add_node | layered | 1000 | 2904 | 506.9 ms | 113.2 MB | 28.6 ms | 305 kB |
| dagri_add_node | layered | 10000 | 29700 | 20.08 s | - | 151.1 ms | 3.1 MB |
| dagri_add_node | layered | 100000 | 299052 | skipped | - | 867.3 ms | 32.3 MB |
| dagri_add_node | dense | 100 | 2175 | 279.4 ms | 13.1 MB | 9.4 ms | 195 kB |
| dagri_add_node | dense | 1000 | 24675 | 6.59 s | - | 218.1 ms | 2.1 MB |
| dagri_add_node | dense | 10000 | 249675 | skipped | - | 668.8 ms | 20.5 MB |
| dagri_add_node | parallel | 100 | 396 | 37.3 ms | 1.8 MB | 1.6 ms | 40 kB |
| dagri_add_node | parallel | 1000 | 3996 | 682.9 ms | 159.2 MB | 18.3 ms | 382 kB |
| dagri_add_node | parallel | 10000 | 39996 | > 30 s | - | 505.1 ms | 4.1 MB |
| dagri_add_node | parallel | 100000 | 399996 | skipped | - | 992.2 ms | 39.5 MB |
| dagri_add_node | gated | 100 | 396 | 56.3 ms | 3.0 MB | 1.3 ms | 50 kB |
| dagri_add_node | gated | 1000 | 3996 | 846.6 ms | 274.3 MB | 43.6 ms | 483 kB |
| dagri_add_node | gated | 10000 | 39996 | > 30 s | - | 406.6 ms | 5.1 MB |
| dagri_add_node | gated | 100000 | 399996 | skipped | - | 2.10 s | 49.6 MB |
| dagri_add_node | gated_fan | 100 | 99 | 9.5 ms | 511 kB | 396 µs | 19 kB |
| dagri_add_node | gated_fan | 1000 | 999 | 223.9 ms | 44.7 MB | 6.3 ms | 171 kB |
| dagri_add_node | gated_fan | 10000 | 9999 | 16.05 s | - | 130.5 ms | 1.8 MB |
| dagri_add_node | gated_fan | 100000 | 99999 | skipped | - | 742.2 ms | 17.6 MB |
| dagri_update_node | chain | 100 | 99 | 12.9 ms | 435 kB | 578 µs | 14 kB |
| dagri_update_node | chain | 1000 | 999 | 234.6 ms | 37.4 MB | 4.5 ms | 128 kB |
| dagri_update_node | chain | 10000 | 9999 | 16.51 s | - | 60.7 ms | 1.4 MB |
| dagri_update_node | chain | 100000 | 99999 | skipped | - | 517.9 ms | 13.4 MB |
| dagri_update_node | fan | 100 | 99 | 9.5 ms | 435 kB | 320 µs | 14 kB |
| dagri_update_node | fan | 1000 | 999 | 231.8 ms | 37.4 MB | 3.9 ms | 128 kB |
| dagri_update_node | fan | 10000 | 9999 | 14.19 s | - | 88.9 ms | 1.4 MB |
| dagri_update_node | fan | 100000 | 99999 | skipped | - | 868.1 ms | 13.4 MB |
| dagri_update_node | layered | 100 | 270 | 33.3 ms | 1.2 MB | 582 µs | 29 kB |
| dagri_update_node | layered | 1000 | 2904 | 495.6 ms | 113.1 MB | 18.9 ms | 288 kB |
| dagri_update_node | layered | 10000 | 29700 | 23.35 s | - | 158.5 ms | 2.9 MB |
| dagri_update_node | layered | 100000 | 299052 | skipped | - | 888.7 ms | 30.7 MB |
| dagri_update_node | dense | 100 | 2175 | 231.8 ms | 13.1 MB | 9.9 ms | 193 kB |
| dagri_update_node | dense | 1000 | 24675 | 5.31 s | - | 159.8 ms | 2.1 MB |
| dagri_update_node | dense | 10000 | 249675 | skipped | - | 672.8 ms | 20.4 MB |
| dagri_update_node | parallel | 100 | 396 | 54.7 ms | 1.8 MB | 1.5 ms | 39 kB |
| dagri_update_node | parallel | 1000 | 3996 | 753.3 ms | 159.2 MB | 16.9 ms | 365 kB |
| dagri_update_node | parallel | 10000 | 39996 | > 30 s | - | 726.8 ms | 3.9 MB |
| dagri_update_node | parallel | 100000 | 399996 | skipped | - | 917.6 ms | 37.8 MB |
| dagri_update_node | gated | 100 | 396 | 92.2 ms | 3.0 MB | 2.1 ms | 49 kB |
| dagri_update_node | gated | 1000 | 3996 | 985.8 ms | 274.3 MB | 44.6 ms | 466 kB |
| dagri_update_node | gated | 10000 | 39996 | > 30 s | - | 252.2 ms | 4.9 MB |
| dagri_update_node | gated | 100000 | 399996 | skipped | - | 2.26 s | 47.9 MB |
| dagri_update_node | gated_fan | 100 | 99 | 7.2 ms | 509 kB | 358 µs | 17 kB |
| dagri_update_node | gated_fan | 1000 | 999 | 279.8 ms | 44.6 MB | 5.8 ms | 154 kB |
| dagri_update_node | gated_fan | 10000 | 9999 | 18.67 s | - | 106.9 ms | 1.7 MB |
| dagri_update_node | gated_fan | 100000 | 99999 | skipped | - | 622.8 ms | 15.9 MB |
| dagri_remove_node | chain | 100 | 99 | 12.0 ms | 443 kB | 546 µs | 22 kB |
| dagri_remove_node | chain | 1000 | 999 | 167.4 ms | 37.5 MB | 7.7 ms | 213 kB |
| dagri_remove_node | chain | 10000 | 9999 | 15.02 s | - | 117.9 ms | 2.5 MB |
| dagri_remove_node | chain | 100000 | 99999 | skipped | - | 894.1 ms | 23.6 MB |
| dagri_remove_node | fan | 100 | 99 | 9.2 ms | 443 kB | 571 µs | 22 kB |
| dagri_remove_node | fan | 1000 | 999 | 190.3 ms | 37.5 MB | 8.4 ms | 213 kB |
| dagri_remove_node | fan | 10000 | 9999 | 15.10 s | - | 150.4 ms | 2.3 MB |
| dagri_remove_node | fan | 100000 | 99999 | skipped | - | 1.58 s | 22.6 MB |
| dagri_remove_node | layered | 100 | 270 | 29.4 ms | 1.2 MB | 1.1 ms | 49 kB |
| dagri_remove_node | layered | 1000 | 2904 | 650.7 ms | 113.4 MB | 53.3 ms | 566 kB |
| dagri_remove_node | layered | 10000 | 29700 | 23.02 s | - | 302.3 ms | 5.7 MB |
| dagri_remove_node | layered | 100000 | 299052 | skipped | - | 1.55 s | 60.1 MB |
| dagri_remove_node | dense | 100 | 2175 | 360.6 ms | 13.4 MB | 19.4 ms | 401 kB |
| dagri_remove_node | dense | 1000 | 24675 | 6.34 s | - | 264.4 ms | 4.3 MB |
| dagri_remove_node | dense | 10000 | 249675 | skipped | - | 1.16 s | 42.7 MB |
| dagri_remove_node | parallel | 100 | 396 | 49.7 ms | 1.9 MB | 2.8 ms | 68 kB |
| dagri_remove_node | parallel | 1000 | 3996 | 799.8 ms | 159.5 MB | 69.1 ms | 717 kB |
| dagri_remove_node | parallel | 10000 | 39996 | 29.07 s | - | 837.4 ms | 7.6 MB |
| dagri_remove_node | parallel | 100000 | 399996 | skipped | - | 1.84 s | 73.8 MB |
| dagri_remove_node | gated | 100 | 396 | 71.0 ms | 3.0 MB | 4.1 ms | 102 kB |
| dagri_remove_node | gated | 1000 | 3996 | 1.06 s | 275.0 MB | 104.1 ms | 1.1 MB |
| dagri_remove_node | gated | 10000 | 39996 | > 30 s | - | 488.3 ms | 11.9 MB |
| dagri_remove_node | gated | 100000 | 399996 | skipped | - | 3.80 s | 115.5 MB |
| dagri_remove_node | gated_fan | 100 | 99 | 15.7 ms | 525 kB | 627 µs | 32 kB |
| dagri_remove_node | gated_fan | 1000 | 999 | 219.0 ms | 44.8 MB | 12.4 ms | 299 kB |
| dagri_remove_node | gated_fan | 10000 | 9999 | 14.92 s | - | 226.3 ms | 3.3 MB |
| dagri_remove_node | gated_fan | 100000 | 99999 | skipped | - | 1.45 s | 31.9 MB |
| dagri_remove_node_first | chain | 100 | 99 | 17.0 ms | 443 kB | 479 µs | 22 kB |
| dagri_remove_node_first | chain | 1000 | 999 | 226.4 ms | 37.5 MB | 7.5 ms | 216 kB |
| dagri_remove_node_first | chain | 10000 | 9999 | 15.35 s | - | 121.7 ms | 2.4 MB |
| dagri_remove_node_first | chain | 100000 | 99999 | skipped | - | 829.5 ms | 22.9 MB |
| dagri_remove_node_first | fan | 100 | 99 | 8.0 ms | 455 kB | 441 µs | 28 kB |
| dagri_remove_node_first | fan | 1000 | 999 | 171.2 ms | 38.3 MB | 7.2 ms | 267 kB |
| dagri_remove_node_first | fan | 10000 | 9999 | 15.14 s | - | 162.5 ms | 2.9 MB |
| dagri_remove_node_first | fan | 100000 | 99999 | skipped | - | 2.44 s | 27.7 MB |
| dagri_remove_node_first | layered | 100 | 270 | 34.8 ms | 1.2 MB | 1.8 ms | 41 kB |
| dagri_remove_node_first | layered | 1000 | 2904 | 794.0 ms | 113.4 MB | 53.7 ms | 557 kB |
| dagri_remove_node_first | layered | 10000 | 29700 | 22.29 s | - | 313.2 ms | 5.6 MB |
| dagri_remove_node_first | layered | 100000 | 299052 | skipped | - | 1.14 s | 60.1 MB |
| dagri_remove_node_first | dense | 100 | 2175 | 517.1 ms | 13.5 MB | 18.0 ms | 402 kB |
| dagri_remove_node_first | dense | 1000 | 24675 | 6.22 s | 1395.6 MB | 292.2 ms | 4.3 MB |
| dagri_remove_node_first | dense | 10000 | 249675 | skipped | - | 1.34 s | 42.7 MB |
| dagri_remove_node_first | parallel | 100 | 396 | 59.6 ms | 1.9 MB | 2.7 ms | 69 kB |
| dagri_remove_node_first | parallel | 1000 | 3996 | 662.1 ms | 159.5 MB | 77.2 ms | 728 kB |
| dagri_remove_node_first | parallel | 10000 | 39996 | 28.24 s | - | 500.7 ms | 7.8 MB |
| dagri_remove_node_first | parallel | 100000 | 399996 | skipped | - | 1.81 s | 75.3 MB |
| dagri_remove_node_first | gated | 100 | 396 | 58.1 ms | 3.0 MB | 4.1 ms | 102 kB |
| dagri_remove_node_first | gated | 1000 | 3996 | 801.3 ms | 275.0 MB | 137.4 ms | 1.1 MB |
| dagri_remove_node_first | gated | 10000 | 39996 | > 30 s | - | 508.7 ms | 11.9 MB |
| dagri_remove_node_first | gated | 100000 | 399996 | skipped | - | 2.27 s | 115.5 MB |
| dagri_remove_node_first | gated_fan | 100 | 99 | 17.8 ms | 615 kB | 591 µs | 41 kB |
| dagri_remove_node_first | gated_fan | 1000 | 999 | 238.3 ms | 52.9 MB | 11.7 ms | 372 kB |
| dagri_remove_node_first | gated_fan | 10000 | 9999 | 14.20 s | - | 172.9 ms | 4.0 MB |
| dagri_remove_node_first | gated_fan | 100000 | 99999 | skipped | - | 1.14 s | 38.3 MB |
| dagri_add_edge | chain | 100 | 99 | 58.6 ms | 1.3 MB | 659 µs | 51 kB |
| dagri_add_edge | chain | 1000 | 999 | 911.6 ms | 112.3 MB | 8.9 ms | 471 kB |
| dagri_add_edge | chain | 10000 | 9999 | > 30 s | - | 131.0 ms | 5.1 MB |
| dagri_add_edge | chain | 100000 | 99999 | skipped | - | 995.3 ms | 48.5 MB |
| dagri_add_edge | fan | 100 | 99 | 39.8 ms | 1.5 MB | 1.2 ms | 51 kB |
| dagri_add_edge | fan | 1000 | 999 | 813.3 ms | 131.9 MB | 12.2 ms | 471 kB |
| dagri_add_edge | fan | 10000 | 9999 | > 30 s | - | 176.2 ms | 5.1 MB |
| dagri_add_edge | fan | 100000 | 99999 | skipped | - | 1.07 s | 48.5 MB |
| dagri_add_edge | layered | 100 | 270 | 106.2 ms | 3.7 MB | 1.3 ms | 112 kB |
| dagri_add_edge | layered | 1000 | 2904 | 1.81 s | 339.6 MB | 60.9 ms | 1.1 MB |
| dagri_add_edge | layered | 10000 | 29700 | > 30 s | - | 366.7 ms | 11.2 MB |
| dagri_add_edge | layered | 100000 | 299052 | skipped | - | 1.43 s | 118.0 MB |
| dagri_add_edge | dense | 100 | 2175 | 744.6 ms | 41.6 MB | 21.6 ms | 771 kB |
| dagri_add_edge | dense | 1000 | 24675 | 28.24 s | - | 294.0 ms | 8.2 MB |
| dagri_add_edge | dense | 10000 | 249675 | skipped | - | 1.43 s | 81.2 MB |
| dagri_add_edge | parallel | 100 | 396 | 216.7 ms | 5.5 MB | 2.8 ms | 139 kB |
| dagri_add_edge | parallel | 1000 | 3996 | 2.83 s | 477.7 MB | 112.2 ms | 1.3 MB |
| dagri_add_edge | parallel | 10000 | 39996 | > 30 s | - | 609.8 ms | 14.1 MB |
| dagri_add_edge | parallel | 100000 | 399996 | skipped | - | 2.06 s | 135.7 MB |
| dagri_add_edge | gated | 100 | 396 | 254.3 ms | 8.9 MB | 5.2 ms | 181 kB |
| dagri_add_edge | gated | 1000 | 3996 | 3.51 s | 823.1 MB | 167.7 ms | 1.7 MB |
| dagri_add_edge | gated | 10000 | 39996 | > 30 s | - | 869.0 ms | 18.5 MB |
| dagri_add_edge | gated | 100000 | 399996 | skipped | - | 3.24 s | 178.3 MB |
| dagri_add_edge | gated_fan | 100 | 99 | 51.8 ms | 1.7 MB | 834 µs | 64 kB |
| dagri_add_edge | gated_fan | 1000 | 999 | 875.3 ms | 153.6 MB | 15.3 ms | 575 kB |
| dagri_add_edge | gated_fan | 10000 | 9999 | > 30 s | - | 218.3 ms | 6.2 MB |
| dagri_add_edge | gated_fan | 100000 | 99999 | skipped | - | 1.54 s | 59.1 MB |
| dagri_update_edge | chain | 100 | 99 | 16.4 ms | 435 kB | 286 µs | 14 kB |
| dagri_update_edge | chain | 1000 | 999 | 239.8 ms | 37.4 MB | 2.3 ms | 128 kB |
| dagri_update_edge | chain | 10000 | 9999 | 12.64 s | - | 65.0 ms | 1.4 MB |
| dagri_update_edge | chain | 100000 | 99999 | skipped | - | 341.3 ms | 13.4 MB |
| dagri_update_edge | fan | 100 | 99 | 11.7 ms | 435 kB | 518 µs | 14 kB |
| dagri_update_edge | fan | 1000 | 999 | 176.1 ms | 37.4 MB | 4.2 ms | 128 kB |
| dagri_update_edge | fan | 10000 | 9999 | 12.98 s | - | 78.4 ms | 1.4 MB |
| dagri_update_edge | fan | 100000 | 99999 | skipped | - | 487.6 ms | 13.4 MB |
| dagri_update_edge | layered | 100 | 270 | 29.3 ms | 1.2 MB | 587 µs | 32 kB |
| dagri_update_edge | layered | 1000 | 2904 | 456.8 ms | 113.2 MB | 19.0 ms | 318 kB |
| dagri_update_edge | layered | 10000 | 29700 | 21.01 s | - | 167.8 ms | 3.3 MB |
| dagri_update_edge | layered | 100000 | 299052 | skipped | - | 650.6 ms | 33.9 MB |
| dagri_update_edge | dense | 100 | 2175 | 270.2 ms | 13.2 MB | 9.4 ms | 226 kB |
| dagri_update_edge | dense | 1000 | 24675 | 6.54 s | - | 132.9 ms | 2.4 MB |
| dagri_update_edge | dense | 10000 | 249675 | skipped | - | 702.0 ms | 24.2 MB |
| dagri_update_edge | parallel | 100 | 396 | 52.7 ms | 1.8 MB | 823 µs | 43 kB |
| dagri_update_edge | parallel | 1000 | 3996 | 885.4 ms | 159.2 MB | 44.1 ms | 413 kB |
| dagri_update_edge | parallel | 10000 | 39996 | > 30 s | - | 254.0 ms | 4.4 MB |
| dagri_update_edge | parallel | 100000 | 399996 | skipped | - | 922.1 ms | 42.6 MB |
| dagri_update_edge | gated | 100 | 396 | 71.7 ms | 3.0 MB | 2.2 ms | 53 kB |
| dagri_update_edge | gated | 1000 | 3996 | 754.9 ms | 274.3 MB | 89.7 ms | 514 kB |
| dagri_update_edge | gated | 10000 | 39996 | > 30 s | - | 278.9 ms | 5.4 MB |
| dagri_update_edge | gated | 100000 | 399996 | skipped | - | 1.48 s | 52.7 MB |
| dagri_update_edge | gated_fan | 100 | 99 | 11.9 ms | 509 kB | 609 µs | 17 kB |
| dagri_update_edge | gated_fan | 1000 | 999 | 307.3 ms | 44.6 MB | 6.4 ms | 154 kB |
| dagri_update_edge | gated_fan | 10000 | 9999 | 12.30 s | - | 78.9 ms | 1.7 MB |
| dagri_update_edge | gated_fan | 100000 | 99999 | skipped | - | 555.8 ms | 15.9 MB |
| dagri_remove_edge | chain | 100 | 99 | 9.8 ms | 436 kB | 325 µs | 16 kB |
| dagri_remove_edge | chain | 1000 | 999 | 158.8 ms | 37.4 MB | 4.4 ms | 148 kB |
| dagri_remove_edge | chain | 10000 | 9999 | 13.23 s | - | 68.4 ms | 1.6 MB |
| dagri_remove_edge | chain | 100000 | 99999 | skipped | - | 416.6 ms | 15.4 MB |
| dagri_remove_edge | fan | 100 | 99 | 8.3 ms | 436 kB | 588 µs | 16 kB |
| dagri_remove_edge | fan | 1000 | 999 | 196.5 ms | 37.4 MB | 5.2 ms | 148 kB |
| dagri_remove_edge | fan | 10000 | 9999 | 13.26 s | - | 67.7 ms | 1.6 MB |
| dagri_remove_edge | fan | 100000 | 99999 | skipped | - | 538.6 ms | 15.4 MB |
| dagri_remove_edge | layered | 100 | 270 | 28.0 ms | 1.2 MB | 647 µs | 37 kB |
| dagri_remove_edge | layered | 1000 | 2904 | 450.9 ms | 113.2 MB | 26.6 ms | 376 kB |
| dagri_remove_edge | layered | 10000 | 29700 | 18.24 s | - | 166.0 ms | 3.8 MB |
| dagri_remove_edge | layered | 100000 | 299052 | skipped | - | 689.6 ms | 39.7 MB |
| dagri_remove_edge | dense | 100 | 2175 | 224.1 ms | 13.2 MB | 9.6 ms | 269 kB |
| dagri_remove_edge | dense | 1000 | 24675 | 6.79 s | - | 138.0 ms | 2.9 MB |
| dagri_remove_edge | dense | 10000 | 249675 | skipped | - | 670.5 ms | 29.1 MB |
| dagri_remove_edge | parallel | 100 | 396 | 41.9 ms | 1.8 MB | 1.8 ms | 51 kB |
| dagri_remove_edge | parallel | 1000 | 3996 | 722.3 ms | 159.3 MB | 31.9 ms | 492 kB |
| dagri_remove_edge | parallel | 10000 | 39996 | > 30 s | - | 271.6 ms | 5.2 MB |
| dagri_remove_edge | parallel | 100000 | 399996 | skipped | - | 929.4 ms | 50.5 MB |
| dagri_remove_edge | gated | 100 | 396 | 74.9 ms | 3.0 MB | 3.1 ms | 85 kB |
| dagri_remove_edge | gated | 1000 | 3996 | 795.6 ms | 274.7 MB | 110.4 ms | 866 kB |
| dagri_remove_edge | gated | 10000 | 39996 | > 30 s | - | 466.6 ms | 8.9 MB |
| dagri_remove_edge | gated | 100000 | 399996 | skipped | - | 1.75 s | 87.9 MB |
| dagri_remove_edge | gated_fan | 100 | 99 | 14.8 ms | 518 kB | 515 µs | 25 kB |
| dagri_remove_edge | gated_fan | 1000 | 999 | 370.2 ms | 44.7 MB | 8.1 ms | 234 kB |
| dagri_remove_edge | gated_fan | 10000 | 9999 | 12.89 s | - | 110.2 ms | 2.6 MB |
| dagri_remove_edge | gated_fan | 100000 | 99999 | skipped | - | 681.1 ms | 24.7 MB |
| dagri_add_gate | chain | 100 | 99 | 7.3 ms | 434 kB | 339 µs | 13 kB |
| dagri_add_gate | chain | 1000 | 999 | 198.4 ms | 37.4 MB | 4.0 ms | 124 kB |
| dagri_add_gate | chain | 10000 | 9999 | 14.13 s | - | 50.2 ms | 1.4 MB |
| dagri_add_gate | chain | 100000 | 99999 | skipped | - | 408.0 ms | 13.0 MB |
| dagri_add_gate | fan | 100 | 99 | 9.6 ms | 434 kB | 564 µs | 13 kB |
| dagri_add_gate | fan | 1000 | 999 | 187.1 ms | 37.4 MB | 4.0 ms | 124 kB |
| dagri_add_gate | fan | 10000 | 9999 | 13.12 s | - | 60.1 ms | 1.4 MB |
| dagri_add_gate | fan | 100000 | 99999 | skipped | - | 466.8 ms | 13.0 MB |
| dagri_add_gate | layered | 100 | 270 | 31.1 ms | 1.2 MB | 602 µs | 31 kB |
| dagri_add_gate | layered | 1000 | 2904 | 920.3 ms | 113.2 MB | 26.8 ms | 305 kB |
| dagri_add_gate | layered | 10000 | 29700 | 17.03 s | - | 143.2 ms | 3.1 MB |
| dagri_add_gate | layered | 100000 | 299052 | skipped | - | 710.5 ms | 32.4 MB |
| dagri_add_gate | dense | 100 | 2175 | 223.3 ms | 13.2 MB | 8.2 ms | 216 kB |
| dagri_add_gate | dense | 1000 | 24675 | 5.72 s | - | 126.4 ms | 2.3 MB |
| dagri_add_gate | dense | 10000 | 249675 | skipped | - | 609.9 ms | 23.0 MB |
| dagri_add_gate | parallel | 100 | 396 | 59.6 ms | 1.8 MB | 807 µs | 42 kB |
| dagri_add_gate | parallel | 1000 | 3996 | 868.1 ms | 159.2 MB | 41.5 ms | 394 kB |
| dagri_add_gate | parallel | 10000 | 39996 | > 30 s | - | 235.5 ms | 4.2 MB |
| dagri_add_gate | parallel | 100000 | 399996 | skipped | - | 912.5 ms | 40.7 MB |
| dagri_add_gate | gated | 100 | 396 | 56.2 ms | 3.0 MB | 1.1 ms | 63 kB |
| dagri_add_gate | gated | 1000 | 3996 | 820.2 ms | 274.4 MB | 48.3 ms | 613 kB |
| dagri_add_gate | gated | 10000 | 39996 | > 30 s | - | 272.5 ms | 6.4 MB |
| dagri_add_gate | gated | 100000 | 399996 | skipped | - | 1.24 s | 62.6 MB |
| dagri_add_gate | gated_fan | 100 | 99 | 17.7 ms | 512 kB | 406 µs | 20 kB |
| dagri_add_gate | gated_fan | 1000 | 999 | 197.0 ms | 44.7 MB | 6.1 ms | 179 kB |
| dagri_add_gate | gated_fan | 10000 | 9999 | 9.60 s | - | 88.4 ms | 1.9 MB |
| dagri_add_gate | gated_fan | 100000 | 99999 | skipped | - | 520.7 ms | 18.4 MB |
| dagri_update_gate | chain | 100 | 99 | 7.0 ms | 433 kB | 302 µs | 12 kB |
| dagri_update_gate | chain | 1000 | 999 | 212.0 ms | 37.4 MB | 3.9 ms | 114 kB |
| dagri_update_gate | chain | 10000 | 9999 | 13.48 s | - | 45.8 ms | 1.3 MB |
| dagri_update_gate | chain | 100000 | 99999 | skipped | - | 321.5 ms | 12.0 MB |
| dagri_update_gate | fan | 100 | 99 | 7.0 ms | 433 kB | 605 µs | 12 kB |
| dagri_update_gate | fan | 1000 | 999 | 257.5 ms | 37.4 MB | 4.3 ms | 114 kB |
| dagri_update_gate | fan | 10000 | 9999 | 11.44 s | - | 61.1 ms | 1.3 MB |
| dagri_update_gate | fan | 100000 | 99999 | skipped | - | 514.1 ms | 12.0 MB |
| dagri_update_gate | layered | 100 | 270 | 33.2 ms | 1.2 MB | 592 µs | 28 kB |
| dagri_update_gate | layered | 1000 | 2904 | 802.4 ms | 113.1 MB | 17.4 ms | 277 kB |
| dagri_update_gate | layered | 10000 | 29700 | 17.62 s | - | 142.4 ms | 2.8 MB |
| dagri_update_gate | layered | 100000 | 299052 | skipped | - | 705.8 ms | 29.5 MB |
| dagri_update_gate | dense | 100 | 2175 | 238.5 ms | 13.1 MB | 9.3 ms | 195 kB |
| dagri_update_gate | dense | 1000 | 24675 | 5.46 s | - | 118.5 ms | 2.1 MB |
| dagri_update_gate | dense | 10000 | 249675 | skipped | - | 625.5 ms | 20.6 MB |
| dagri_update_gate | parallel | 100 | 396 | 66.3 ms | 1.8 MB | 947 µs | 38 kB |
| dagri_update_gate | parallel | 1000 | 3996 | 582.9 ms | 159.2 MB | 28.9 ms | 356 kB |
| dagri_update_gate | parallel | 10000 | 39996 | > 30 s | - | 183.6 ms | 3.8 MB |
| dagri_update_gate | parallel | 100000 | 399996 | skipped | - | 822.7 ms | 36.9 MB |
| dagri_update_gate | gated | 100 | 396 | 54.8 ms | 3.0 MB | 1.1 ms | 53 kB |
| dagri_update_gate | gated | 1000 | 3996 | 773.9 ms | 274.3 MB | 30.3 ms | 514 kB |
| dagri_update_gate | gated | 10000 | 39996 | > 30 s | - | 281.6 ms | 5.4 MB |
| dagri_update_gate | gated | 100000 | 399996 | skipped | - | 1.15 s | 52.7 MB |
| dagri_update_gate | gated_fan | 100 | 99 | 11.8 ms | 509 kB | 700 µs | 17 kB |
| dagri_update_gate | gated_fan | 1000 | 999 | 375.4 ms | 44.6 MB | 6.2 ms | 154 kB |
| dagri_update_gate | gated_fan | 10000 | 9999 | 10.38 s | - | 76.6 ms | 1.7 MB |
| dagri_update_gate | gated_fan | 100000 | 99999 | skipped | - | 732.1 ms | 15.9 MB |
| dagri_resolve_gate | chain | 100 | 99 | 10.2 ms | 433 kB | 306 µs | 12 kB |
| dagri_resolve_gate | chain | 1000 | 999 | 408.6 ms | 37.4 MB | 3.5 ms | 114 kB |
| dagri_resolve_gate | chain | 10000 | 9999 | 12.60 s | - | 48.7 ms | 1.3 MB |
| dagri_resolve_gate | chain | 100000 | 99999 | skipped | - | 427.9 ms | 12.0 MB |
| dagri_resolve_gate | fan | 100 | 99 | 10.1 ms | 433 kB | 345 µs | 12 kB |
| dagri_resolve_gate | fan | 1000 | 999 | 161.1 ms | 37.4 MB | 4.2 ms | 114 kB |
| dagri_resolve_gate | fan | 10000 | 9999 | 10.84 s | - | 59.5 ms | 1.3 MB |
| dagri_resolve_gate | fan | 100000 | 99999 | skipped | - | 563.0 ms | 12.0 MB |
| dagri_resolve_gate | layered | 100 | 270 | 33.0 ms | 1.2 MB | 1.1 ms | 28 kB |
| dagri_resolve_gate | layered | 1000 | 2904 | 591.8 ms | 113.1 MB | 28.1 ms | 277 kB |
| dagri_resolve_gate | layered | 10000 | 29700 | 18.92 s | - | 144.1 ms | 2.8 MB |
| dagri_resolve_gate | layered | 100000 | 299052 | skipped | - | 715.5 ms | 29.5 MB |
| dagri_resolve_gate | dense | 100 | 2175 | 290.0 ms | 13.1 MB | 8.5 ms | 195 kB |
| dagri_resolve_gate | dense | 1000 | 24675 | 5.01 s | - | 136.6 ms | 2.1 MB |
| dagri_resolve_gate | dense | 10000 | 249675 | skipped | - | 588.5 ms | 20.6 MB |
| dagri_resolve_gate | parallel | 100 | 396 | 39.3 ms | 1.8 MB | 1.4 ms | 38 kB |
| dagri_resolve_gate | parallel | 1000 | 3996 | 732.9 ms | 159.2 MB | 32.1 ms | 356 kB |
| dagri_resolve_gate | parallel | 10000 | 39996 | 26.29 s | - | 225.5 ms | 3.8 MB |
| dagri_resolve_gate | parallel | 100000 | 399996 | skipped | - | 857.9 ms | 36.9 MB |
| dagri_resolve_gate | gated | 100 | 396 | 62.1 ms | 3.0 MB | 2.3 ms | 53 kB |
| dagri_resolve_gate | gated | 1000 | 3996 | 892.9 ms | 274.3 MB | 29.5 ms | 514 kB |
| dagri_resolve_gate | gated | 10000 | 39996 | > 30 s | - | 298.1 ms | 5.4 MB |
| dagri_resolve_gate | gated | 100000 | 399996 | skipped | - | 1.30 s | 52.7 MB |
| dagri_resolve_gate | gated_fan | 100 | 99 | 13.2 ms | 509 kB | 666 µs | 17 kB |
| dagri_resolve_gate | gated_fan | 1000 | 999 | 323.1 ms | 44.6 MB | 5.9 ms | 154 kB |
| dagri_resolve_gate | gated_fan | 10000 | 9999 | 10.13 s | - | 79.5 ms | 1.7 MB |
| dagri_resolve_gate | gated_fan | 100000 | 99999 | skipped | - | 540.3 ms | 15.9 MB |
| dagri_reopen_gate | chain | 100 | 99 | 14.4 ms | 433 kB | 305 µs | 12 kB |
| dagri_reopen_gate | chain | 1000 | 999 | 187.3 ms | 37.4 MB | 4.0 ms | 114 kB |
| dagri_reopen_gate | chain | 10000 | 9999 | 12.92 s | - | 49.1 ms | 1.3 MB |
| dagri_reopen_gate | chain | 100000 | 99999 | skipped | - | 479.9 ms | 12.0 MB |
| dagri_reopen_gate | fan | 100 | 99 | 9.1 ms | 433 kB | 524 µs | 12 kB |
| dagri_reopen_gate | fan | 1000 | 999 | 208.3 ms | 37.4 MB | 3.9 ms | 114 kB |
| dagri_reopen_gate | fan | 10000 | 9999 | 12.18 s | - | 65.5 ms | 1.3 MB |
| dagri_reopen_gate | fan | 100000 | 99999 | skipped | - | 486.3 ms | 12.0 MB |
| dagri_reopen_gate | layered | 100 | 270 | 39.4 ms | 1.2 MB | 1.1 ms | 28 kB |
| dagri_reopen_gate | layered | 1000 | 2904 | 422.8 ms | 113.1 MB | 52.1 ms | 277 kB |
| dagri_reopen_gate | layered | 10000 | 29700 | 19.35 s | - | 140.0 ms | 2.8 MB |
| dagri_reopen_gate | layered | 100000 | 299052 | skipped | - | 652.5 ms | 29.5 MB |
| dagri_reopen_gate | dense | 100 | 2175 | 242.9 ms | 13.1 MB | 9.0 ms | 195 kB |
| dagri_reopen_gate | dense | 1000 | 24675 | 5.06 s | - | 138.1 ms | 2.1 MB |
| dagri_reopen_gate | dense | 10000 | 249675 | skipped | - | 608.1 ms | 20.6 MB |
| dagri_reopen_gate | parallel | 100 | 396 | 44.8 ms | 1.8 MB | 1.5 ms | 38 kB |
| dagri_reopen_gate | parallel | 1000 | 3996 | 653.4 ms | 159.2 MB | 41.9 ms | 356 kB |
| dagri_reopen_gate | parallel | 10000 | 39996 | 28.18 s | - | 213.5 ms | 3.8 MB |
| dagri_reopen_gate | parallel | 100000 | 399996 | skipped | - | 852.2 ms | 36.9 MB |
| dagri_reopen_gate | gated | 100 | 396 | 60.8 ms | 3.0 MB | 2.4 ms | 53 kB |
| dagri_reopen_gate | gated | 1000 | 3996 | 810.0 ms | 274.3 MB | 46.1 ms | 514 kB |
| dagri_reopen_gate | gated | 10000 | 39996 | > 30 s | - | 306.8 ms | 5.4 MB |
| dagri_reopen_gate | gated | 100000 | 399996 | skipped | - | 1.55 s | 52.7 MB |
| dagri_reopen_gate | gated_fan | 100 | 99 | 9.8 ms | 509 kB | 355 µs | 17 kB |
| dagri_reopen_gate | gated_fan | 1000 | 999 | 193.4 ms | 44.6 MB | 5.0 ms | 154 kB |
| dagri_reopen_gate | gated_fan | 10000 | 9999 | 11.51 s | - | 69.1 ms | 1.7 MB |
| dagri_reopen_gate | gated_fan | 100000 | 99999 | skipped | - | 621.3 ms | 15.9 MB |
| dagri_remove_gate | chain | 100 | 99 | 20.3 ms | 433 kB | 515 µs | 12 kB |
| dagri_remove_gate | chain | 1000 | 999 | 226.4 ms | 37.4 MB | 3.7 ms | 116 kB |
| dagri_remove_gate | chain | 10000 | 9999 | 11.51 s | - | 44.0 ms | 1.3 MB |
| dagri_remove_gate | chain | 100000 | 99999 | skipped | - | 365.5 ms | 12.1 MB |
| dagri_remove_gate | fan | 100 | 99 | 7.6 ms | 433 kB | 527 µs | 12 kB |
| dagri_remove_gate | fan | 1000 | 999 | 276.4 ms | 37.4 MB | 4.5 ms | 116 kB |
| dagri_remove_gate | fan | 10000 | 9999 | 11.17 s | - | 50.1 ms | 1.3 MB |
| dagri_remove_gate | fan | 100000 | 99999 | skipped | - | 485.7 ms | 12.1 MB |
| dagri_remove_gate | layered | 100 | 270 | 35.2 ms | 1.2 MB | 1.1 ms | 28 kB |
| dagri_remove_gate | layered | 1000 | 2904 | 460.6 ms | 113.1 MB | 43.2 ms | 281 kB |
| dagri_remove_gate | layered | 10000 | 29700 | 19.22 s | - | 151.7 ms | 2.9 MB |
| dagri_remove_gate | layered | 100000 | 299052 | skipped | - | 693.0 ms | 30.0 MB |
| dagri_remove_gate | dense | 100 | 2175 | 248.1 ms | 13.1 MB | 9.8 ms | 199 kB |
| dagri_remove_gate | dense | 1000 | 24675 | 6.97 s | - | 131.0 ms | 2.1 MB |
| dagri_remove_gate | dense | 10000 | 249675 | skipped | - | 714.5 ms | 21.0 MB |
| dagri_remove_gate | parallel | 100 | 396 | 49.4 ms | 1.8 MB | 1.3 ms | 38 kB |
| dagri_remove_gate | parallel | 1000 | 3996 | 615.9 ms | 159.2 MB | 40.4 ms | 362 kB |
| dagri_remove_gate | parallel | 10000 | 39996 | 29.48 s | - | 198.0 ms | 3.9 MB |
| dagri_remove_gate | parallel | 100000 | 399996 | skipped | - | 891.6 ms | 37.5 MB |
| dagri_remove_gate | gated | 100 | 396 | 57.5 ms | 3.0 MB | 2.1 ms | 60 kB |
| dagri_remove_gate | gated | 1000 | 3996 | 1.03 s | 274.4 MB | 40.9 ms | 578 kB |
| dagri_remove_gate | gated | 10000 | 39996 | > 30 s | - | 219.5 ms | 6.1 MB |
| dagri_remove_gate | gated | 100000 | 399996 | skipped | - | 2.06 s | 59.1 MB |
| dagri_remove_gate | gated_fan | 100 | 99 | 6.7 ms | 511 kB | 348 µs | 19 kB |
| dagri_remove_gate | gated_fan | 1000 | 999 | 195.8 ms | 44.7 MB | 6.3 ms | 170 kB |
| dagri_remove_gate | gated_fan | 10000 | 9999 | 11.49 s | - | 66.9 ms | 1.8 MB |
| dagri_remove_gate | gated_fan | 100000 | 99999 | skipped | - | 1.63 s | 17.5 MB |
| reject_malformed_edge_first | chain | 100 | 99 | 12.9 ms | 11 kB | 3.6 ms | 52 kB |
| reject_malformed_edge_first | chain | 1000 | 999 | 10.6 ms | 11 kB | 12.0 ms | 350 kB |
| reject_malformed_edge_first | chain | 10000 | 9999 | 6.0 ms | 11 kB | 67.2 ms | 3.4 MB |
| reject_malformed_edge_first | chain | 100000 | 99999 | 5.2 ms | 11 kB | 529.3 ms | 33.7 MB |
| reject_malformed_edge_first | layered | 100 | 270 | 8.4 ms | 11 kB | 5.5 ms | 103 kB |
| reject_malformed_edge_first | layered | 1000 | 2904 | 6.2 ms | 11 kB | 53.8 ms | 922 kB |
| reject_malformed_edge_first | layered | 10000 | 29700 | 3.8 ms | 11 kB | 272.1 ms | 9.4 MB |
| reject_malformed_edge_first | layered | 100000 | 299052 | 2.4 ms | 11 kB | 894.9 ms | 93.4 MB |
| reject_malformed_edge_middle | chain | 100 | 99 | 19.5 ms | 221 kB | 4.1 ms | 52 kB |
| reject_malformed_edge_middle | chain | 1000 | 999 | 137.1 ms | 18.3 MB | 12.3 ms | 350 kB |
| reject_malformed_edge_middle | chain | 10000 | 9999 | 5.56 s | - | 66.7 ms | 3.4 MB |
| reject_malformed_edge_middle | chain | 100000 | 99999 | skipped | - | 650.7 ms | 33.7 MB |
| reject_malformed_edge_middle | layered | 100 | 270 | 30.2 ms | 586 kB | 5.0 ms | 103 kB |
| reject_malformed_edge_middle | layered | 1000 | 2904 | 197.6 ms | 53.2 MB | 22.0 ms | 922 kB |
| reject_malformed_edge_middle | layered | 10000 | 29700 | 8.58 s | - | 191.9 ms | 9.4 MB |
| reject_malformed_edge_middle | layered | 100000 | 299052 | skipped | - | 960.7 ms | 93.4 MB |
| reject_malformed_edge_last | chain | 100 | 99 | 37.4 ms | 431 kB | 5.3 ms | 52 kB |
| reject_malformed_edge_last | chain | 1000 | 999 | 202.3 ms | 36.6 MB | 12.3 ms | 350 kB |
| reject_malformed_edge_last | chain | 10000 | 9999 | 10.42 s | - | 69.3 ms | 3.4 MB |
| reject_malformed_edge_last | chain | 100000 | 99999 | skipped | - | 501.6 ms | 33.7 MB |
| reject_malformed_edge_last | layered | 100 | 270 | 57.5 ms | 1.2 MB | 6.2 ms | 103 kB |
| reject_malformed_edge_last | layered | 1000 | 2904 | 461.0 ms | 106.3 MB | 27.0 ms | 922 kB |
| reject_malformed_edge_last | layered | 10000 | 29700 | 14.61 s | - | 209.0 ms | 9.4 MB |
| reject_malformed_edge_last | layered | 100000 | 299052 | skipped | - | 963.5 ms | 93.4 MB |
| reject_missing_from_first | chain | 100 | 99 | 16.4 ms | 11 kB | 4.2 ms | 54 kB |
| reject_missing_from_first | chain | 1000 | 999 | 8.2 ms | 11 kB | 13.8 ms | 375 kB |
| reject_missing_from_first | chain | 10000 | 9999 | 3.4 ms | 11 kB | 102.6 ms | 3.7 MB |
| reject_missing_from_first | chain | 100000 | 99999 | 3.6 ms | 11 kB | 643.2 ms | 36.1 MB |
| reject_missing_from_first | layered | 100 | 270 | 13.6 ms | 11 kB | 7.0 ms | 110 kB |
| reject_missing_from_first | layered | 1000 | 2904 | 7.8 ms | 11 kB | 35.8 ms | 992 kB |
| reject_missing_from_first | layered | 10000 | 29700 | 3.4 ms | 11 kB | 255.0 ms | 10.1 MB |
| reject_missing_from_first | layered | 100000 | 299052 | 2.5 ms | 11 kB | 1.08 s | 100.6 MB |
| reject_missing_from_middle | chain | 100 | 99 | 19.2 ms | 221 kB | 5.3 ms | 54 kB |
| reject_missing_from_middle | chain | 1000 | 999 | 142.7 ms | 18.3 MB | 16.2 ms | 375 kB |
| reject_missing_from_middle | chain | 10000 | 9999 | 5.32 s | 2311.5 MB | 123.9 ms | 3.7 MB |
| reject_missing_from_middle | chain | 100000 | 99999 | skipped | - | 525.6 ms | 36.1 MB |
| reject_missing_from_middle | layered | 100 | 270 | 35.3 ms | 586 kB | 7.3 ms | 110 kB |
| reject_missing_from_middle | layered | 1000 | 2904 | 218.3 ms | 53.2 MB | 50.0 ms | 992 kB |
| reject_missing_from_middle | layered | 10000 | 29700 | 7.42 s | - | 290.3 ms | 10.1 MB |
| reject_missing_from_middle | layered | 100000 | 299052 | skipped | - | 1.28 s | 100.6 MB |
| reject_missing_from_last | chain | 100 | 99 | 23.1 ms | 431 kB | 5.2 ms | 54 kB |
| reject_missing_from_last | chain | 1000 | 999 | 317.2 ms | 36.6 MB | 14.7 ms | 375 kB |
| reject_missing_from_last | chain | 10000 | 9999 | 10.63 s | - | 123.9 ms | 3.7 MB |
| reject_missing_from_last | chain | 100000 | 99999 | skipped | - | 590.7 ms | 36.1 MB |
| reject_missing_from_last | layered | 100 | 270 | 47.3 ms | 1.2 MB | 5.0 ms | 110 kB |
| reject_missing_from_last | layered | 1000 | 2904 | 483.4 ms | 106.3 MB | 56.2 ms | 992 kB |
| reject_missing_from_last | layered | 10000 | 29700 | 16.27 s | - | 296.0 ms | 10.1 MB |
| reject_missing_from_last | layered | 100000 | 299052 | skipped | - | 1.53 s | 100.6 MB |
| reject_dangling_from_first | chain | 100 | 99 | 11.5 ms | 15 kB | 4.5 ms | 62 kB |
| reject_dangling_from_first | chain | 1000 | 999 | 19.8 ms | 48 kB | 14.4 ms | 440 kB |
| reject_dangling_from_first | chain | 10000 | 9999 | 8.0 ms | 473 kB | 130.7 ms | 4.5 MB |
| reject_dangling_from_first | chain | 100000 | 99999 | 26.5 ms | 4.1 MB | 633.6 ms | 43.3 MB |
| reject_dangling_from_first | layered | 100 | 270 | 9.0 ms | 15 kB | 8.0 ms | 119 kB |
| reject_dangling_from_first | layered | 1000 | 2904 | 7.9 ms | 48 kB | 66.6 ms | 1.1 MB |
| reject_dangling_from_first | layered | 10000 | 29700 | 4.4 ms | 473 kB | 306.4 ms | 11.1 MB |
| reject_dangling_from_first | layered | 100000 | 299052 | 14.2 ms | 4.1 MB | 1.91 s | 110.1 MB |
| reject_dangling_from_middle | chain | 100 | 99 | 17.0 ms | 225 kB | 4.0 ms | 62 kB |
| reject_dangling_from_middle | chain | 1000 | 999 | 108.7 ms | 18.3 MB | 16.2 ms | 440 kB |
| reject_dangling_from_middle | chain | 10000 | 9999 | 5.35 s | - | 136.8 ms | 4.5 MB |
| reject_dangling_from_middle | chain | 100000 | 99999 | skipped | - | 634.7 ms | 43.3 MB |
| reject_dangling_from_middle | layered | 100 | 270 | 26.8 ms | 590 kB | 7.7 ms | 119 kB |
| reject_dangling_from_middle | layered | 1000 | 2904 | 249.0 ms | 53.2 MB | 70.5 ms | 1.1 MB |
| reject_dangling_from_middle | layered | 10000 | 29700 | 7.64 s | - | 261.3 ms | 11.1 MB |
| reject_dangling_from_middle | layered | 100000 | 299052 | skipped | - | 1.34 s | 110.1 MB |
| reject_dangling_from_last | chain | 100 | 99 | 24.5 ms | 436 kB | 5.2 ms | 62 kB |
| reject_dangling_from_last | chain | 1000 | 999 | 191.4 ms | 36.6 MB | 13.2 ms | 440 kB |
| reject_dangling_from_last | chain | 10000 | 9999 | 8.82 s | - | 161.9 ms | 4.5 MB |
| reject_dangling_from_last | chain | 100000 | 99999 | skipped | - | 589.8 ms | 43.3 MB |
| reject_dangling_from_last | layered | 100 | 270 | 45.6 ms | 1.2 MB | 5.3 ms | 119 kB |
| reject_dangling_from_last | layered | 1000 | 2904 | 498.9 ms | 106.4 MB | 70.4 ms | 1.1 MB |
| reject_dangling_from_last | layered | 10000 | 29700 | 15.76 s | - | 241.0 ms | 11.1 MB |
| reject_dangling_from_last | layered | 100000 | 299052 | skipped | - | 1.20 s | 110.1 MB |
| reject_dangling_to_first | chain | 100 | 99 | 17.0 ms | 15 kB | 6.2 ms | 65 kB |
| reject_dangling_to_first | chain | 1000 | 999 | 9.6 ms | 48 kB | 14.5 ms | 468 kB |
| reject_dangling_to_first | chain | 10000 | 9999 | 7.2 ms | 473 kB | 143.9 ms | 4.8 MB |
| reject_dangling_to_first | chain | 100000 | 99999 | 28.9 ms | 4.1 MB | 1.06 s | 46.3 MB |
| reject_dangling_to_first | layered | 100 | 270 | 10.1 ms | 15 kB | 6.0 ms | 124 kB |
| reject_dangling_to_first | layered | 1000 | 2904 | 7.9 ms | 48 kB | 50.6 ms | 1.1 MB |
| reject_dangling_to_first | layered | 10000 | 29700 | 3.9 ms | 473 kB | 288.1 ms | 11.7 MB |
| reject_dangling_to_first | layered | 100000 | 299052 | 16.1 ms | 4.1 MB | 1.32 s | 115.6 MB |
| reject_dangling_to_middle | chain | 100 | 99 | 15.1 ms | 225 kB | 6.5 ms | 65 kB |
| reject_dangling_to_middle | chain | 1000 | 999 | 109.6 ms | 18.3 MB | 13.8 ms | 468 kB |
| reject_dangling_to_middle | chain | 10000 | 9999 | 5.15 s | - | 142.7 ms | 4.8 MB |
| reject_dangling_to_middle | chain | 100000 | 99999 | skipped | - | 587.3 ms | 46.3 MB |
| reject_dangling_to_middle | layered | 100 | 270 | 18.7 ms | 590 kB | 5.3 ms | 124 kB |
| reject_dangling_to_middle | layered | 1000 | 2904 | 218.9 ms | 53.2 MB | 49.5 ms | 1.1 MB |
| reject_dangling_to_middle | layered | 10000 | 29700 | 9.44 s | - | 331.0 ms | 11.7 MB |
| reject_dangling_to_middle | layered | 100000 | 299052 | skipped | - | 1.40 s | 115.6 MB |
| reject_dangling_to_last | chain | 100 | 99 | 32.4 ms | 436 kB | 6.7 ms | 65 kB |
| reject_dangling_to_last | chain | 1000 | 999 | 247.1 ms | 36.6 MB | 14.5 ms | 468 kB |
| reject_dangling_to_last | chain | 10000 | 9999 | 9.27 s | - | 180.1 ms | 4.8 MB |
| reject_dangling_to_last | chain | 100000 | 99999 | skipped | - | 614.3 ms | 46.3 MB |
| reject_dangling_to_last | layered | 100 | 270 | 27.7 ms | 1.2 MB | 7.6 ms | 124 kB |
| reject_dangling_to_last | layered | 1000 | 2904 | 488.4 ms | 106.4 MB | 41.4 ms | 1.1 MB |
| reject_dangling_to_last | layered | 10000 | 29700 | 21.61 s | - | 302.6 ms | 11.7 MB |
| reject_dangling_to_last | layered | 100000 | 299052 | skipped | - | 1.31 s | 115.6 MB |
| reject_self_loop_first | chain | 100 | 99 | 14.5 ms | 18 kB | 6.7 ms | 66 kB |
| reject_self_loop_first | chain | 1000 | 999 | 14.8 ms | 44 kB | 14.8 ms | 465 kB |
| reject_self_loop_first | chain | 10000 | 9999 | 8.0 ms | 347 kB | 165.4 ms | 4.7 MB |
| reject_self_loop_first | chain | 100000 | 99999 | 18.4 ms | 3.1 MB | 572.9 ms | 45.7 MB |
| reject_self_loop_first | layered | 100 | 270 | 10.0 ms | 18 kB | 8.9 ms | 126 kB |
| reject_self_loop_first | layered | 1000 | 2904 | 8.0 ms | 44 kB | 42.9 ms | 1.1 MB |
| reject_self_loop_first | layered | 10000 | 29700 | 6.0 ms | 347 kB | 288.8 ms | 11.7 MB |
| reject_self_loop_first | layered | 100000 | 299052 | 18.3 ms | 3.1 MB | 1.43 s | 115.7 MB |
| reject_self_loop_middle | chain | 100 | 99 | 19.6 ms | 229 kB | 6.9 ms | 66 kB |
| reject_self_loop_middle | chain | 1000 | 999 | 165.0 ms | 18.3 MB | 14.2 ms | 465 kB |
| reject_self_loop_middle | chain | 10000 | 9999 | 4.93 s | 2311.8 MB | 170.2 ms | 4.7 MB |
| reject_self_loop_middle | chain | 100000 | 99999 | 31.97 s | - | 624.7 ms | 45.7 MB |
| reject_self_loop_middle | layered | 100 | 270 | 29.4 ms | 593 kB | 8.3 ms | 126 kB |
| reject_self_loop_middle | layered | 1000 | 2904 | 229.6 ms | 53.2 MB | 44.3 ms | 1.1 MB |
| reject_self_loop_middle | layered | 10000 | 29700 | 9.19 s | - | 275.8 ms | 11.7 MB |
| reject_self_loop_middle | layered | 100000 | 299052 | skipped | - | 1.57 s | 115.7 MB |
| reject_self_loop_last | chain | 100 | 99 | 19.1 ms | 439 kB | 4.2 ms | 66 kB |
| reject_self_loop_last | chain | 1000 | 999 | 212.8 ms | 36.6 MB | 15.2 ms | 465 kB |
| reject_self_loop_last | chain | 10000 | 9999 | 9.37 s | - | 235.2 ms | 4.7 MB |
| reject_self_loop_last | chain | 100000 | 99999 | skipped | - | 619.3 ms | 45.7 MB |
| reject_self_loop_last | layered | 100 | 270 | 36.1 ms | 1.2 MB | 8.5 ms | 126 kB |
| reject_self_loop_last | layered | 1000 | 2904 | 496.8 ms | 106.4 MB | 35.2 ms | 1.1 MB |
| reject_self_loop_last | layered | 10000 | 29700 | 16.01 s | - | 336.1 ms | 11.7 MB |
| reject_self_loop_last | layered | 100000 | 299052 | skipped | - | 1.20 s | 115.7 MB |
| reject_malformed_gate_first | chain | 100 | 99 | 24.2 ms | 436 kB | 5.6 ms | 28 kB |
| reject_malformed_gate_first | chain | 1000 | 999 | 289.1 ms | 36.6 MB | 9.8 ms | 143 kB |
| reject_malformed_gate_first | chain | 10000 | 9999 | 8.49 s | - | 77.7 ms | 1.4 MB |
| reject_malformed_gate_first | chain | 100000 | 99999 | skipped | - | 295.6 ms | 13.2 MB |
| reject_malformed_gate_first | layered | 100 | 270 | 48.7 ms | 1.2 MB | 6.9 ms | 45 kB |
| reject_malformed_gate_first | layered | 1000 | 2904 | 421.2 ms | 106.4 MB | 29.0 ms | 329 kB |
| reject_malformed_gate_first | layered | 10000 | 29700 | 13.46 s | - | 162.8 ms | 3.2 MB |
| reject_malformed_gate_first | layered | 100000 | 299052 | skipped | - | 604.8 ms | 33.3 MB |
| reject_malformed_gate_middle | chain | 100 | 99 | 29.3 ms | 439 kB | 3.8 ms | 28 kB |
| reject_malformed_gate_middle | chain | 1000 | 999 | 255.4 ms | 37.0 MB | 10.7 ms | 143 kB |
| reject_malformed_gate_middle | chain | 10000 | 9999 | 9.74 s | - | 84.2 ms | 1.4 MB |
| reject_malformed_gate_middle | chain | 100000 | 99999 | skipped | - | 286.7 ms | 13.2 MB |
| reject_malformed_gate_middle | layered | 100 | 270 | 54.2 ms | 1.2 MB | 6.9 ms | 45 kB |
| reject_malformed_gate_middle | layered | 1000 | 2904 | 501.1 ms | 109.7 MB | 30.6 ms | 329 kB |
| reject_malformed_gate_middle | layered | 10000 | 29700 | 12.19 s | - | 137.0 ms | 3.2 MB |
| reject_malformed_gate_middle | layered | 100000 | 299052 | skipped | - | 621.8 ms | 33.3 MB |
| reject_malformed_gate_last | chain | 100 | 99 | 23.0 ms | 443 kB | 4.0 ms | 28 kB |
| reject_malformed_gate_last | chain | 1000 | 999 | 312.6 ms | 37.4 MB | 11.0 ms | 143 kB |
| reject_malformed_gate_last | chain | 10000 | 9999 | 9.54 s | - | 78.3 ms | 1.4 MB |
| reject_malformed_gate_last | chain | 100000 | 99999 | skipped | - | 315.9 ms | 13.2 MB |
| reject_malformed_gate_last | layered | 100 | 270 | 37.8 ms | 1.2 MB | 6.6 ms | 45 kB |
| reject_malformed_gate_last | layered | 1000 | 2904 | 547.0 ms | 113.1 MB | 25.1 ms | 329 kB |
| reject_malformed_gate_last | layered | 10000 | 29700 | 12.47 s | - | 150.1 ms | 3.2 MB |
| reject_malformed_gate_last | layered | 100000 | 299052 | skipped | - | 640.4 ms | 33.3 MB |
| reject_dangling_gate_first | chain | 100 | 99 | 26.1 ms | 436 kB | 6.2 ms | 30 kB |
| reject_dangling_gate_first | chain | 1000 | 999 | 307.5 ms | 36.6 MB | 20.3 ms | 169 kB |
| reject_dangling_gate_first | chain | 10000 | 9999 | 8.92 s | - | 56.3 ms | 1.7 MB |
| reject_dangling_gate_first | chain | 100000 | 99999 | skipped | - | 325.4 ms | 16.0 MB |
| reject_dangling_gate_first | layered | 100 | 270 | 43.1 ms | 1.2 MB | 6.8 ms | 53 kB |
| reject_dangling_gate_first | layered | 1000 | 2904 | 482.1 ms | 106.4 MB | 25.8 ms | 412 kB |
| reject_dangling_gate_first | layered | 10000 | 29700 | 13.43 s | - | 165.5 ms | 4.0 MB |
| reject_dangling_gate_first | layered | 100000 | 299052 | skipped | - | 716.5 ms | 42.6 MB |
| reject_dangling_gate_middle | chain | 100 | 99 | 33.1 ms | 440 kB | 6.5 ms | 30 kB |
| reject_dangling_gate_middle | chain | 1000 | 999 | 358.7 ms | 37.0 MB | 30.1 ms | 169 kB |
| reject_dangling_gate_middle | chain | 10000 | 9999 | 8.59 s | - | 69.2 ms | 1.7 MB |
| reject_dangling_gate_middle | chain | 100000 | 99999 | skipped | - | 319.0 ms | 16.0 MB |
| reject_dangling_gate_middle | layered | 100 | 270 | 47.2 ms | 1.2 MB | 7.3 ms | 53 kB |
| reject_dangling_gate_middle | layered | 1000 | 2904 | 436.9 ms | 109.8 MB | 28.1 ms | 412 kB |
| reject_dangling_gate_middle | layered | 10000 | 29700 | 13.26 s | - | 178.2 ms | 4.0 MB |
| reject_dangling_gate_middle | layered | 100000 | 299052 | skipped | - | 844.6 ms | 42.6 MB |
| reject_dangling_gate_last | chain | 100 | 99 | 20.6 ms | 444 kB | 6.5 ms | 30 kB |
| reject_dangling_gate_last | chain | 1000 | 999 | 291.3 ms | 37.4 MB | 30.2 ms | 169 kB |
| reject_dangling_gate_last | chain | 10000 | 9999 | 9.99 s | - | 68.2 ms | 1.7 MB |
| reject_dangling_gate_last | chain | 100000 | 99999 | skipped | - | 317.7 ms | 16.0 MB |
| reject_dangling_gate_last | layered | 100 | 270 | 33.9 ms | 1.2 MB | 7.2 ms | 53 kB |
| reject_dangling_gate_last | layered | 1000 | 2904 | 427.6 ms | 113.1 MB | 25.7 ms | 412 kB |
| reject_dangling_gate_last | layered | 10000 | 29700 | 14.40 s | - | 150.2 ms | 4.0 MB |
| reject_dangling_gate_last | layered | 100000 | 299052 | skipped | - | 991.1 ms | 42.6 MB |
| build_by_edits | chain | 100 | 99 | 749.0 ms | 63.5 MB | 60.0 ms | 3.3 MB |
| build_by_edits | chain | 300 | 299 | 8.59 s | - | 348.0 ms | 30.4 MB |
| build_by_edits | chain | 1000 | 999 | 170.66 s | - | 2.44 s | 309.4 MB |
| build_by_edits | chain | 3000 | 2999 | - | - | 22.52 s | - |
| build_by_edits | chain | 10000 | 9999 | - | - | 279.50 s | - |

Growth exponent of time (and of allocated memory) in V between the two largest finished sizes

| operation | shape | time before | mem before | time after | mem after |
|---|---|---:|---:|---:|---:|
| validate_graph | chain | 1.59 | 1.94 | 0.95 | 0.97 |
| validate_graph | fan | 2.02 | 1.94 | 1.02 | 0.97 |
| validate_graph | layered | 1.18 | 1.97 | 0.62 | 1.02 |
| validate_graph | dense | 1.60 | - | 1.02 | 1.00 |
| validate_graph | parallel | 1.43 | 1.94 | 0.58 | 0.98 |
| validate_graph | gated | 1.17 | 1.97 | 1.10 | 1.03 |
| validate_graph | gated_fan | 2.02 | 1.94 | 1.13 | 0.98 |
| dagri_node | chain | 1.45 | 1.94 | 0.75 | 0.97 |
| dagri_node | fan | 1.99 | 1.94 | 1.11 | 0.97 |
| dagri_node | layered | 1.47 | 1.97 | 0.62 | 1.02 |
| dagri_node | dense | 1.52 | - | 1.16 | 1.00 |
| dagri_node | parallel | 1.43 | 1.94 | 1.22 | 0.98 |
| dagri_node | gated | 1.49 | 1.97 | 0.96 | 0.99 |
| dagri_node | gated_fan | 2.03 | 1.94 | 1.07 | 0.98 |
| dagri_edge | chain | 2.01 | 1.94 | 0.89 | 0.97 |
| dagri_edge | fan | 1.46 | 1.94 | 1.13 | 0.97 |
| dagri_edge | layered | 1.32 | 1.97 | 0.66 | 1.02 |
| dagri_edge | dense | 1.43 | - | 1.21 | 1.00 |
| dagri_edge | parallel | 1.54 | 1.94 | 1.07 | 0.98 |
| dagri_edge | gated | 1.52 | 1.96 | 1.02 | 0.99 |
| dagri_edge | gated_fan | 1.89 | 1.94 | 1.13 | 0.98 |
| dagri_gate | chain | 1.91 | 1.94 | 0.76 | 0.97 |
| dagri_gate | fan | 1.37 | 1.94 | 1.13 | 0.97 |
| dagri_gate | layered | 1.55 | 1.97 | 0.66 | 1.02 |
| dagri_gate | dense | 1.49 | - | 1.25 | 1.00 |
| dagri_gate | parallel | 1.14 | 1.94 | 0.93 | 0.98 |
| dagri_gate | gated | 1.83 | 1.96 | 0.94 | 0.99 |
| dagri_gate | gated_fan | 1.77 | 1.94 | 1.13 | 0.98 |
| dagri_nodes | chain | 1.95 | 1.94 | 0.67 | 0.97 |
| dagri_nodes | fan | 2.14 | 1.94 | 1.03 | 0.97 |
| dagri_nodes | layered | 1.30 | 1.97 | 0.59 | 1.02 |
| dagri_nodes | dense | 1.66 | - | 1.19 | 1.00 |
| dagri_nodes | parallel | 1.32 | 1.94 | 0.91 | 0.98 |
| dagri_nodes | gated | 1.67 | 1.97 | 0.94 | 0.99 |
| dagri_nodes | gated_fan | 1.90 | 1.94 | 1.11 | 0.98 |
| dagri_edges | chain | 1.87 | 1.94 | 0.67 | 0.97 |
| dagri_edges | fan | 2.03 | 1.94 | 1.08 | 0.97 |
| dagri_edges | layered | 1.48 | 1.97 | 0.70 | 1.02 |
| dagri_edges | dense | 1.68 | - | 1.20 | 1.00 |
| dagri_edges | parallel | 1.43 | 1.94 | 1.00 | 0.98 |
| dagri_edges | gated | 1.61 | 1.97 | 1.07 | 0.99 |
| dagri_edges | gated_fan | 1.90 | 1.94 | 1.22 | 0.98 |
| dagri_gates | chain | 1.67 | 1.94 | 0.70 | 0.97 |
| dagri_gates | fan | 2.07 | 1.94 | 1.13 | 0.97 |
| dagri_gates | layered | 1.45 | 1.97 | 0.76 | 1.02 |
| dagri_gates | dense | 1.73 | - | 1.13 | 1.00 |
| dagri_gates | parallel | 1.70 | 1.94 | 0.51 | 0.98 |
| dagri_gates | gated | 1.72 | 1.97 | 1.37 | 0.99 |
| dagri_gates | gated_fan | 1.84 | 1.94 | 1.56 | 0.98 |
| dagri_upstream | chain | 1.76 | 1.93 | 0.93 | 0.98 |
| dagri_upstream | fan | 1.87 | 1.93 | 1.16 | 0.98 |
| dagri_upstream | layered | 1.70 | 1.96 | 0.71 | 1.01 |
| dagri_upstream | dense | 1.44 | - | 1.18 | 1.00 |
| dagri_upstream | parallel | 1.67 | 1.94 | 0.74 | 0.99 |
| dagri_upstream | gated | 1.54 | 1.96 | 0.93 | 0.99 |
| dagri_upstream | gated_fan | 1.73 | 1.94 | 1.40 | 0.98 |
| dagri_downstream | chain | 1.87 | 1.93 | 0.98 | 0.98 |
| dagri_downstream | fan | 1.95 | 1.93 | 1.10 | 0.98 |
| dagri_downstream | layered | 1.62 | 1.96 | 0.61 | 1.01 |
| dagri_downstream | dense | 1.47 | - | 1.03 | 1.00 |
| dagri_downstream | parallel | 1.55 | 1.94 | 1.03 | 0.99 |
| dagri_downstream | gated | 1.56 | 1.96 | 0.83 | 0.99 |
| dagri_downstream | gated_fan | 1.71 | 1.94 | 1.24 | 0.98 |
| dagri_incoming_edges | chain | 1.75 | 1.93 | 0.93 | 0.98 |
| dagri_incoming_edges | fan | 1.87 | 1.93 | 1.06 | 0.98 |
| dagri_incoming_edges | layered | 1.54 | 1.96 | 0.65 | 1.01 |
| dagri_incoming_edges | dense | 1.57 | - | 1.05 | 1.00 |
| dagri_incoming_edges | parallel | 1.53 | 1.94 | 1.08 | 0.99 |
| dagri_incoming_edges | gated | 1.26 | 1.96 | 0.85 | 0.99 |
| dagri_incoming_edges | gated_fan | 1.77 | 1.94 | 1.08 | 0.98 |
| dagri_outgoing_edges | chain | 1.79 | 1.93 | 0.90 | 0.98 |
| dagri_outgoing_edges | fan | 2.00 | 1.93 | 1.11 | 0.98 |
| dagri_outgoing_edges | layered | 1.31 | 1.96 | 0.61 | 1.01 |
| dagri_outgoing_edges | dense | 1.53 | - | 0.84 | 1.00 |
| dagri_outgoing_edges | parallel | 1.65 | 1.94 | 1.05 | 0.99 |
| dagri_outgoing_edges | gated | 1.44 | 1.96 | 0.74 | 0.99 |
| dagri_outgoing_edges | gated_fan | 1.63 | 1.94 | 1.05 | 0.98 |
| dagri_ancestors | chain | 1.26 | 1.94 | 1.07 | 0.98 |
| dagri_ancestors | fan | 1.27 | 1.94 | 1.18 | 0.98 |
| dagri_ancestors | layered | 1.84 | 1.96 | 0.69 | 1.02 |
| dagri_ancestors | dense | - | - | 0.80 | 0.99 |
| dagri_ancestors | parallel | 1.60 | - | 1.05 | 1.03 |
| dagri_ancestors | gated | 1.31 | 1.96 | 0.72 | 1.03 |
| dagri_ancestors | gated_fan | 1.37 | 1.95 | 1.12 | 0.98 |
| dagri_descendants | chain | 1.35 | 1.94 | 0.89 | 0.98 |
| dagri_descendants | fan | 1.25 | 1.95 | 1.22 | 0.98 |
| dagri_descendants | layered | 1.54 | 2.00 | 0.73 | 1.02 |
| dagri_descendants | dense | - | - | 0.67 | 0.99 |
| dagri_descendants | parallel | 1.76 | - | 1.26 | 1.03 |
| dagri_descendants | gated | 1.51 | 1.96 | 0.90 | 1.03 |
| dagri_descendants | gated_fan | 1.63 | 1.95 | 0.83 | 0.98 |
| dagri_has_path | chain | 1.24 | 1.94 | 0.67 | 0.98 |
| dagri_has_path | fan | 1.50 | 1.95 | 1.25 | 0.98 |
| dagri_has_path | layered | 1.38 | 2.00 | 0.68 | 1.02 |
| dagri_has_path | dense | - | - | 1.02 | 0.99 |
| dagri_has_path | parallel | 1.65 | 1.94 | 0.98 | 1.03 |
| dagri_has_path | gated | 1.48 | 1.96 | 0.60 | 0.98 |
| dagri_has_path | gated_fan | 1.36 | 1.95 | 0.76 | 0.98 |
| dagri_roots | chain | 1.65 | 1.93 | 0.77 | 0.97 |
| dagri_roots | fan | 1.79 | 1.93 | 1.38 | 0.97 |
| dagri_roots | layered | 1.42 | 1.96 | 0.71 | 1.02 |
| dagri_roots | dense | 1.37 | - | 0.59 | 0.99 |
| dagri_roots | parallel | 1.29 | 1.94 | 0.84 | 0.97 |
| dagri_roots | gated | 1.54 | 1.96 | 0.50 | 0.98 |
| dagri_roots | gated_fan | 1.74 | 1.93 | 0.58 | 0.97 |
| dagri_leaves | chain | 1.85 | 1.93 | 0.95 | 0.97 |
| dagri_leaves | fan | 1.74 | 1.93 | 1.30 | 0.97 |
| dagri_leaves | layered | 1.35 | 1.96 | 0.70 | 1.02 |
| dagri_leaves | dense | 1.17 | - | 0.71 | 0.99 |
| dagri_leaves | parallel | 1.19 | 1.94 | 0.79 | 0.97 |
| dagri_leaves | gated | 1.43 | 1.96 | 0.65 | 0.98 |
| dagri_leaves | gated_fan | 1.68 | 1.94 | 0.80 | 0.97 |
| dagri_topo_order | chain | 1.29 | 1.94 | 0.96 | 0.98 |
| dagri_topo_order | fan | 1.61 | 1.95 | 1.16 | 0.98 |
| dagri_topo_order | layered | 1.27 | 1.97 | 0.72 | 1.02 |
| dagri_topo_order | dense | 1.45 | - | 0.82 | 0.99 |
| dagri_topo_order | parallel | 1.11 | 1.94 | 1.10 | 1.03 |
| dagri_topo_order | gated | 1.59 | 1.96 | 0.72 | 0.98 |
| dagri_topo_order | gated_fan | 1.30 | 1.95 | 0.61 | 0.98 |
| dagri_topo_order_subset | chain | 1.26 | 1.93 | 1.01 | 0.98 |
| dagri_topo_order_subset | fan | 1.43 | 1.94 | 1.12 | 0.98 |
| dagri_topo_order_subset | layered | 1.29 | 1.97 | 0.86 | 1.02 |
| dagri_topo_order_subset | dense | 1.35 | - | 0.60 | 0.99 |
| dagri_topo_order_subset | parallel | 1.40 | 1.94 | 0.90 | 0.98 |
| dagri_topo_order_subset | gated | 1.44 | 1.96 | 0.63 | 0.98 |
| dagri_topo_order_subset | gated_fan | 1.23 | 1.95 | 0.76 | 0.98 |
| dagri_topo_order_cycle | chain | - | - | 0.79 | 0.98 |
| dagri_topo_order_cycle | fan | 1.20 | 1.92 | 1.14 | 0.98 |
| dagri_topo_order_cycle | layered | 1.91 | - | 0.73 | 1.02 |
| dagri_topo_order_cycle | dense | 1.41 | - | 0.91 | 0.99 |
| dagri_topo_order_cycle | parallel | - | - | 0.89 | 0.98 |
| dagri_topo_order_cycle | gated | - | - | 0.56 | 0.98 |
| dagri_topo_order_cycle | gated_fan | 1.01 | 1.93 | 0.76 | 0.98 |
| dagri_recompute_state | chain | 1.86 | 1.94 | 0.80 | 0.98 |
| dagri_recompute_state | fan | 1.59 | 1.95 | 1.07 | 0.98 |
| dagri_recompute_state | layered | 1.36 | 2.05 | 0.66 | 1.02 |
| dagri_recompute_state | dense | 1.57 | - | 1.11 | 0.99 |
| dagri_recompute_state | parallel | 1.50 | 2.02 | 0.86 | 0.98 |
| dagri_recompute_state | gated | 1.52 | - | 0.78 | 0.98 |
| dagri_recompute_state | gated_fan | 1.47 | 1.95 | 0.49 | 0.98 |
| dagri_eligible | chain | 1.44 | 1.93 | 0.94 | 0.97 |
| dagri_eligible | fan | 1.78 | 1.93 | 0.92 | 0.97 |
| dagri_eligible | layered | 1.64 | 1.97 | 0.60 | 1.02 |
| dagri_eligible | dense | 1.33 | - | 1.14 | 1.00 |
| dagri_eligible | parallel | 1.34 | 1.94 | 0.56 | 0.98 |
| dagri_eligible | gated | 1.60 | 1.96 | 0.70 | 0.99 |
| dagri_eligible | gated_fan | 1.70 | 1.94 | 0.83 | 0.98 |
| dagri_blocked | chain | 1.72 | 1.93 | 0.87 | 0.98 |
| dagri_blocked | fan | 1.71 | 1.93 | 0.75 | 0.98 |
| dagri_blocked | layered | 1.58 | 1.97 | 0.59 | 1.02 |
| dagri_blocked | dense | 1.33 | - | 1.01 | 1.00 |
| dagri_blocked | parallel | 1.20 | 1.94 | 0.69 | 0.98 |
| dagri_blocked | gated | 1.33 | 1.96 | 0.68 | 0.99 |
| dagri_blocked | gated_fan | 1.47 | 1.94 | 1.08 | 0.98 |
| dagri_terminal | chain | 1.16 | 1.94 | 0.89 | 0.98 |
| dagri_terminal | fan | 1.22 | 1.94 | 0.73 | 0.98 |
| dagri_terminal | layered | 1.13 | 1.97 | 0.59 | 1.02 |
| dagri_terminal | dense | 1.24 | - | 1.16 | 1.03 |
| dagri_terminal | parallel | 1.39 | 1.94 | 0.66 | 0.98 |
| dagri_terminal | gated | 1.43 | - | 0.69 | 0.98 |
| dagri_terminal | gated_fan | 1.62 | 1.94 | 1.01 | 0.98 |
| dagri_terminal_targets | chain | 1.53 | 1.96 | 1.00 | 0.98 |
| dagri_terminal_targets | fan | 1.35 | 1.94 | 0.61 | 0.98 |
| dagri_terminal_targets | layered | 1.53 | 1.95 | 0.38 | 1.02 |
| dagri_terminal_targets | dense | - | - | 0.61 | 0.99 |
| dagri_terminal_targets | parallel | 1.52 | 1.95 | 0.72 | 0.98 |
| dagri_terminal_targets | gated | 1.31 | 1.97 | 0.68 | 0.98 |
| dagri_terminal_targets | gated_fan | 1.23 | 1.94 | 0.87 | 0.98 |
| dagri_plan | chain | 2.23 | - | 0.96 | 1.04 |
| dagri_plan | fan | 1.33 | 1.94 | 0.74 | 1.04 |
| dagri_plan | layered | - | - | 0.68 | 1.02 |
| dagri_plan | dense | - | - | 0.79 | 1.00 |
| dagri_plan | parallel | 1.61 | - | 0.67 | 1.04 |
| dagri_plan | gated | 1.53 | - | 0.59 | 1.03 |
| dagri_plan | gated_fan | 1.57 | 1.94 | 0.70 | 1.03 |
| dagri_plan_targets_holds | chain | 1.94 | - | 0.95 | 1.04 |
| dagri_plan_targets_holds | fan | 1.52 | 1.94 | 0.99 | 0.98 |
| dagri_plan_targets_holds | layered | - | - | 0.25 | 1.00 |
| dagri_plan_targets_holds | dense | - | - | 0.79 | 1.00 |
| dagri_plan_targets_holds | parallel | 1.61 | - | 0.78 | 1.04 |
| dagri_plan_targets_holds | gated | 1.42 | - | 0.58 | 1.03 |
| dagri_plan_targets_holds | gated_fan | 1.22 | 1.94 | 0.86 | 1.04 |
| dagri_order_edges | chain | 0.97 | 1.00 | 1.03 | 1.00 |
| dagri_order_edges | fan | 1.10 | 1.00 | 0.76 | 1.00 |
| dagri_order_edges | layered | 1.04 | 1.00 | 0.68 | 1.00 |
| dagri_order_edges | dense | 1.25 | 1.01 | 0.79 | 1.01 |
| dagri_order_edges | parallel | 0.89 | 1.00 | 0.76 | 1.00 |
| dagri_order_edges | gated | 1.03 | 1.00 | 0.57 | 1.00 |
| dagri_order_edges | gated_fan | 1.10 | 1.00 | 0.99 | 1.00 |
| dagri_edge_ids | chain | 1.19 | 0.97 | 1.29 | 0.97 |
| dagri_edge_ids | fan | 1.11 | 0.97 | 0.85 | 0.97 |
| dagri_edge_ids | layered | 1.03 | 1.06 | 0.70 | 1.06 |
| dagri_edge_ids | dense | 1.19 | 0.98 | 0.82 | 0.98 |
| dagri_edge_ids | parallel | 1.03 | 0.97 | 0.82 | 0.97 |
| dagri_edge_ids | gated | 1.14 | 0.97 | 0.60 | 0.97 |
| dagri_edge_ids | gated_fan | 1.20 | 0.97 | 1.09 | 0.97 |
| dagri_graph_diff | chain | 1.28 | 1.91 | 1.11 | 0.97 |
| dagri_graph_diff | fan | 1.66 | 1.91 | 1.09 | 0.97 |
| dagri_graph_diff | layered | 1.32 | 1.94 | 0.63 | 1.00 |
| dagri_graph_diff | dense | 1.24 | - | 0.86 | 1.01 |
| dagri_graph_diff | parallel | 1.25 | 1.92 | 0.82 | 1.05 |
| dagri_graph_diff | gated | 1.22 | 1.95 | 0.47 | 1.05 |
| dagri_graph_diff | gated_fan | 1.66 | 1.91 | 0.67 | 1.05 |
| dagri_graph_diff_values | chain | 1.13 | 1.91 | 1.15 | 1.05 |
| dagri_graph_diff_values | fan | 1.37 | 1.91 | 1.21 | 0.97 |
| dagri_graph_diff_values | layered | 1.19 | 1.94 | 0.78 | 1.00 |
| dagri_graph_diff_values | dense | 1.25 | - | 0.74 | 1.01 |
| dagri_graph_diff_values | parallel | 1.21 | 1.92 | 0.80 | 1.05 |
| dagri_graph_diff_values | gated | 1.06 | 1.95 | 0.72 | 1.05 |
| dagri_graph_diff_values | gated_fan | 1.35 | 1.91 | 1.08 | 1.05 |
| dagri_nodes_df | chain | 1.98 | 1.93 | 1.42 | 1.03 |
| dagri_nodes_df | fan | 1.72 | 1.93 | 0.88 | 0.98 |
| dagri_nodes_df | layered | 1.71 | 1.97 | 0.74 | 1.02 |
| dagri_nodes_df | dense | 1.13 | - | 0.62 | 1.00 |
| dagri_nodes_df | parallel | 1.16 | 1.94 | 0.73 | 0.98 |
| dagri_nodes_df | gated | 1.28 | 1.96 | 0.81 | 0.99 |
| dagri_nodes_df | gated_fan | 1.62 | 1.94 | 0.96 | 0.98 |
| dagri_edges_df | chain | 1.96 | 1.93 | 0.82 | 0.98 |
| dagri_edges_df | fan | 1.63 | 1.93 | 0.83 | 0.98 |
| dagri_edges_df | layered | 1.46 | 1.96 | 0.49 | 1.01 |
| dagri_edges_df | dense | 0.98 | - | 0.46 | 1.00 |
| dagri_edges_df | parallel | 1.16 | 1.94 | 0.60 | 0.99 |
| dagri_edges_df | gated | 1.15 | 1.96 | 0.73 | 1.02 |
| dagri_edges_df | gated_fan | 1.84 | 1.94 | 1.34 | 1.03 |
| dagri_gates_df | chain | 1.91 | 1.94 | 0.95 | 0.97 |
| dagri_gates_df | fan | 1.52 | 1.94 | 0.85 | 0.97 |
| dagri_gates_df | layered | 1.54 | 1.97 | 0.37 | 1.02 |
| dagri_gates_df | dense | 1.26 | - | 0.53 | 1.00 |
| dagri_gates_df | parallel | 1.28 | 1.94 | 0.41 | 0.98 |
| dagri_gates_df | gated | 0.95 | 1.96 | 0.75 | 1.02 |
| dagri_gates_df | gated_fan | 1.93 | 1.94 | 0.89 | 0.98 |
| dagri_mermaid | chain | 1.20 | 1.96 | 0.87 | 1.07 |
| dagri_mermaid | fan | 1.07 | 1.96 | 0.62 | 1.04 |
| dagri_mermaid | layered | 1.16 | 1.99 | 0.65 | 1.11 |
| dagri_mermaid | dense | - | - | 0.62 | 0.99 |
| dagri_mermaid | parallel | 1.14 | 1.97 | 0.58 | 1.04 |
| dagri_mermaid | gated | 1.14 | 1.97 | 0.60 | 1.11 |
| dagri_mermaid | gated_fan | 1.05 | 1.96 | 0.83 | 1.03 |
| print_graph | chain | -0.17 | 0.00 | -0.10 | 0.00 |
| print_graph | fan | -0.24 | 0.00 | -0.33 | 0.00 |
| print_graph | layered | -0.14 | 0.00 | -0.30 | 0.00 |
| print_graph | dense | -0.14 | 0.00 | -0.51 | 0.00 |
| print_graph | parallel | -0.15 | 0.00 | -0.77 | 0.00 |
| print_graph | gated | 0.24 | 0.00 | -0.27 | 0.00 |
| print_graph | gated_fan | -0.06 | 0.00 | -0.61 | 0.00 |
| print_plan | chain | -0.01 | - | 0.04 | - |
| print_plan | fan | 0.13 | - | -0.07 | - |
| print_plan | layered | -0.14 | - | -0.35 | - |
| print_plan | dense | -0.06 | - | -0.27 | - |
| print_plan | parallel | -0.02 | - | -0.46 | - |
| print_plan | gated | -0.11 | - | -0.28 | - |
| print_plan | gated_fan | -0.09 | - | 0.00 | - |
| dagri_add_node | chain | 2.02 | 1.93 | 0.91 | 0.98 |
| dagri_add_node | fan | 1.66 | 1.93 | 1.03 | 0.98 |
| dagri_add_node | layered | 1.60 | 1.97 | 0.76 | 1.02 |
| dagri_add_node | dense | 1.37 | - | 0.49 | 1.00 |
| dagri_add_node | parallel | 1.26 | 1.94 | 0.29 | 0.98 |
| dagri_add_node | gated | 1.18 | 1.96 | 0.71 | 0.99 |
| dagri_add_node | gated_fan | 1.86 | 1.94 | 0.75 | 0.98 |
| dagri_update_node | chain | 1.85 | 1.93 | 0.93 | 0.97 |
| dagri_update_node | fan | 1.79 | 1.93 | 0.99 | 0.97 |
| dagri_update_node | layered | 1.67 | 1.97 | 0.75 | 1.02 |
| dagri_update_node | dense | 1.36 | - | 0.62 | 1.00 |
| dagri_update_node | parallel | 1.14 | 1.94 | 0.10 | 0.98 |
| dagri_update_node | gated | 1.03 | 1.96 | 0.95 | 0.99 |
| dagri_update_node | gated_fan | 1.82 | 1.94 | 0.77 | 0.98 |
| dagri_remove_node | chain | 1.95 | 1.93 | 0.88 | 0.98 |
| dagri_remove_node | fan | 1.90 | 1.93 | 1.02 | 0.98 |
| dagri_remove_node | layered | 1.55 | 1.96 | 0.71 | 1.02 |
| dagri_remove_node | dense | 1.25 | - | 0.64 | 0.99 |
| dagri_remove_node | parallel | 1.56 | 1.93 | 0.34 | 0.98 |
| dagri_remove_node | gated | 1.17 | 1.96 | 0.89 | 0.99 |
| dagri_remove_node | gated_fan | 1.83 | 1.93 | 0.81 | 0.99 |
| dagri_remove_node_first | chain | 1.83 | 1.93 | 0.83 | 0.99 |
| dagri_remove_node_first | fan | 1.95 | 1.93 | 1.18 | 0.98 |
| dagri_remove_node_first | layered | 1.45 | 1.96 | 0.56 | 1.03 |
| dagri_remove_node_first | dense | 1.08 | 2.02 | 0.66 | 0.99 |
| dagri_remove_node_first | parallel | 1.63 | 1.93 | 0.56 | 0.99 |
| dagri_remove_node_first | gated | 1.14 | 1.96 | 0.65 | 0.99 |
| dagri_remove_node_first | gated_fan | 1.78 | 1.93 | 0.82 | 0.98 |
| dagri_add_edge | chain | 1.19 | 1.93 | 0.88 | 0.98 |
| dagri_add_edge | fan | 1.31 | 1.94 | 0.78 | 0.98 |
| dagri_add_edge | layered | 1.23 | 1.97 | 0.59 | 1.02 |
| dagri_add_edge | dense | 1.58 | - | 0.69 | 0.99 |
| dagri_add_edge | parallel | 1.12 | 1.94 | 0.53 | 0.98 |
| dagri_add_edge | gated | 1.14 | 1.96 | 0.57 | 0.98 |
| dagri_add_edge | gated_fan | 1.23 | 1.95 | 0.85 | 0.98 |
| dagri_update_edge | chain | 1.72 | 1.93 | 0.72 | 0.97 |
| dagri_update_edge | fan | 1.87 | 1.93 | 0.79 | 0.97 |
| dagri_update_edge | layered | 1.66 | 1.97 | 0.59 | 1.02 |
| dagri_update_edge | dense | 1.38 | - | 0.72 | 1.00 |
| dagri_update_edge | parallel | 1.23 | 1.94 | 0.56 | 0.98 |
| dagri_update_edge | gated | 1.02 | 1.96 | 0.72 | 0.99 |
| dagri_update_edge | gated_fan | 1.60 | 1.94 | 0.85 | 0.98 |
| dagri_remove_edge | chain | 1.92 | 1.93 | 0.78 | 0.98 |
| dagri_remove_edge | fan | 1.83 | 1.93 | 0.90 | 0.98 |
| dagri_remove_edge | layered | 1.61 | 1.97 | 0.62 | 1.01 |
| dagri_remove_edge | dense | 1.48 | - | 0.69 | 1.00 |
| dagri_remove_edge | parallel | 1.24 | 1.94 | 0.53 | 0.99 |
| dagri_remove_edge | gated | 1.03 | 1.96 | 0.58 | 0.99 |
| dagri_remove_edge | gated_fan | 1.54 | 1.94 | 0.79 | 0.99 |
| dagri_add_gate | chain | 1.85 | 1.94 | 0.91 | 0.97 |
| dagri_add_gate | fan | 1.85 | 1.94 | 0.89 | 0.97 |
| dagri_add_gate | layered | 1.27 | 1.97 | 0.70 | 1.02 |
| dagri_add_gate | dense | 1.41 | - | 0.68 | 1.00 |
| dagri_add_gate | parallel | 1.16 | 1.94 | 0.59 | 0.98 |
| dagri_add_gate | gated | 1.16 | 1.96 | 0.66 | 0.99 |
| dagri_add_gate | gated_fan | 1.69 | 1.94 | 0.77 | 0.98 |
| dagri_update_gate | chain | 1.80 | 1.94 | 0.85 | 0.97 |
| dagri_update_gate | fan | 1.65 | 1.94 | 0.93 | 0.97 |
| dagri_update_gate | layered | 1.34 | 1.97 | 0.70 | 1.02 |
| dagri_update_gate | dense | 1.36 | - | 0.72 | 1.00 |
| dagri_update_gate | parallel | 0.94 | 1.94 | 0.65 | 0.98 |
| dagri_update_gate | gated | 1.15 | 1.96 | 0.61 | 0.99 |
| dagri_update_gate | gated_fan | 1.44 | 1.94 | 0.98 | 0.98 |
| dagri_resolve_gate | chain | 1.49 | 1.94 | 0.94 | 0.97 |
| dagri_resolve_gate | fan | 1.83 | 1.94 | 0.98 | 0.97 |
| dagri_resolve_gate | layered | 1.50 | 1.97 | 0.70 | 1.02 |
| dagri_resolve_gate | dense | 1.24 | - | 0.63 | 1.00 |
| dagri_resolve_gate | parallel | 1.55 | 1.94 | 0.58 | 0.98 |
| dagri_resolve_gate | gated | 1.16 | 1.96 | 0.64 | 0.99 |
| dagri_resolve_gate | gated_fan | 1.50 | 1.94 | 0.83 | 0.98 |
| dagri_reopen_gate | chain | 1.84 | 1.94 | 0.99 | 0.97 |
| dagri_reopen_gate | fan | 1.77 | 1.94 | 0.87 | 0.97 |
| dagri_reopen_gate | layered | 1.66 | 1.97 | 0.67 | 1.02 |
| dagri_reopen_gate | dense | 1.32 | - | 0.64 | 1.00 |
| dagri_reopen_gate | parallel | 1.63 | 1.94 | 0.60 | 0.98 |
| dagri_reopen_gate | gated | 1.12 | 1.96 | 0.70 | 0.99 |
| dagri_reopen_gate | gated_fan | 1.77 | 1.94 | 0.95 | 0.98 |
| dagri_remove_gate | chain | 1.71 | 1.94 | 0.92 | 0.97 |
| dagri_remove_gate | fan | 1.61 | 1.94 | 0.99 | 0.97 |
| dagri_remove_gate | layered | 1.62 | 1.97 | 0.66 | 1.02 |
| dagri_remove_gate | dense | 1.45 | - | 0.74 | 1.00 |
| dagri_remove_gate | parallel | 1.68 | 1.94 | 0.65 | 0.98 |
| dagri_remove_gate | gated | 1.25 | 1.96 | 0.97 | 0.99 |
| dagri_remove_gate | gated_fan | 1.77 | 1.94 | 1.39 | 0.98 |
| reject_malformed_edge_first | chain | -0.06 | 0.00 | 0.90 | 0.99 |
| reject_malformed_edge_first | layered | -0.19 | 0.00 | 0.52 | 1.00 |
| reject_malformed_edge_middle | chain | 1.61 | 1.92 | 0.99 | 0.99 |
| reject_malformed_edge_middle | layered | 1.64 | 1.96 | 0.70 | 1.00 |
| reject_malformed_edge_last | chain | 1.71 | 1.93 | 0.86 | 0.99 |
| reject_malformed_edge_last | layered | 1.50 | 1.96 | 0.66 | 1.00 |
| reject_missing_from_first | chain | 0.02 | 0.00 | 0.80 | 0.99 |
| reject_missing_from_first | layered | -0.13 | 0.00 | 0.63 | 1.00 |
| reject_missing_from_middle | chain | 1.57 | 2.10 | 0.63 | 0.99 |
| reject_missing_from_middle | layered | 1.53 | 1.96 | 0.64 | 1.00 |
| reject_missing_from_last | chain | 1.53 | 1.93 | 0.68 | 0.99 |
| reject_missing_from_last | layered | 1.53 | 1.96 | 0.71 | 1.00 |
| reject_dangling_from_first | chain | 0.52 | 0.94 | 0.69 | 0.99 |
| reject_dangling_from_first | layered | 0.51 | 0.94 | 0.80 | 1.00 |
| reject_dangling_from_middle | chain | 1.69 | 1.91 | 0.67 | 0.99 |
| reject_dangling_from_middle | layered | 1.49 | 1.96 | 0.71 | 1.00 |
| reject_dangling_from_last | chain | 1.66 | 1.92 | 0.56 | 0.99 |
| reject_dangling_from_last | layered | 1.50 | 1.96 | 0.70 | 1.00 |
| reject_dangling_to_first | chain | 0.60 | 0.94 | 0.87 | 0.98 |
| reject_dangling_to_first | layered | 0.61 | 0.94 | 0.66 | 1.00 |
| reject_dangling_to_middle | chain | 1.67 | 1.91 | 0.61 | 0.98 |
| reject_dangling_to_middle | layered | 1.63 | 1.96 | 0.63 | 1.00 |
| reject_dangling_to_last | chain | 1.57 | 1.92 | 0.53 | 0.98 |
| reject_dangling_to_last | layered | 1.65 | 1.96 | 0.64 | 1.00 |
| reject_self_loop_first | chain | 0.36 | 0.95 | 0.54 | 0.99 |
| reject_self_loop_first | layered | 0.48 | 0.95 | 0.69 | 1.00 |
| reject_self_loop_middle | chain | 0.81 | 2.10 | 0.56 | 0.99 |
| reject_self_loop_middle | layered | 1.60 | 1.95 | 0.76 | 1.00 |
| reject_self_loop_last | chain | 1.64 | 1.92 | 0.42 | 0.99 |
| reject_self_loop_last | layered | 1.51 | 1.96 | 0.55 | 1.00 |
| reject_malformed_gate_first | chain | 1.47 | 1.92 | 0.58 | 0.97 |
| reject_malformed_gate_first | layered | 1.50 | 1.96 | 0.57 | 1.01 |
| reject_malformed_gate_middle | chain | 1.58 | 1.93 | 0.53 | 0.97 |
| reject_malformed_gate_middle | layered | 1.39 | 1.96 | 0.66 | 1.01 |
| reject_malformed_gate_last | chain | 1.48 | 1.93 | 0.61 | 0.97 |
| reject_malformed_gate_last | layered | 1.36 | 1.96 | 0.63 | 1.01 |
| reject_dangling_gate_first | chain | 1.46 | 1.92 | 0.76 | 0.97 |
| reject_dangling_gate_first | layered | 1.44 | 1.96 | 0.64 | 1.03 |
| reject_dangling_gate_middle | chain | 1.38 | 1.93 | 0.66 | 0.97 |
| reject_dangling_gate_middle | layered | 1.48 | 1.96 | 0.68 | 1.03 |
| reject_dangling_gate_last | chain | 1.54 | 1.93 | 0.67 | 0.97 |
| reject_dangling_gate_last | layered | 1.53 | 1.96 | 0.82 | 1.03 |
| build_by_edits | chain | 2.48 | - | 2.09 | 1.93 |
