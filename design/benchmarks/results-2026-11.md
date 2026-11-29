# Benchmark results, November 2026

`origin/master` at 64a114b ("before") against the branch
`perf/measure-and-fix` ("after"), each installed into its own library and
run with `bench.R` at the default settings (budget 5 s, interrupt after 30 s),
one process per shape running in parallel.

The machine (12 cores, Linux, R 4.6.2) was shared with several unrelated
builds and test suites while these ran; the load average stayed around 15 to
20. Absolute times are therefore several times slower than on an idle machine
and noisy by up to a factor of two between neighbouring rows. The growth
exponents and the before/after ratios are the useful part. "skipped" means
the operation exceeded the 5 s budget at the previous size; "> 30 s" means a
single call was interrupted. Allocations are only measured for calls under the
budget. The before run of the layered and parallel shapes was stopped by a
time limit during its 10 000-node pass, so a few of those rows are missing;
at 100 000 nodes they would all have been skipped.

| operation | shape | V | E | before | mem before | after | mem after |
|---|---|---:|---:|---:|---:|---:|---:|
| validate_graph | chain | 100 | 99 | 12.4 ms | 433 kB | 527 µs | 11 kB |
| validate_graph | chain | 1000 | 999 | 1.02 s | 37.4 MB | 5.7 ms | 104 kB |
| validate_graph | chain | 10000 | 9999 | 14.46 s | - | 57.4 ms | 1.2 MB |
| validate_graph | chain | 100000 | 99999 | skipped | - | 551.4 ms | 11.0 MB |
| validate_graph | fan | 100 | 99 | 13.2 ms | 433 kB | 546 µs | 11 kB |
| validate_graph | fan | 1000 | 999 | 314.0 ms | 37.4 MB | 6.5 ms | 104 kB |
| validate_graph | fan | 10000 | 9999 | 19.70 s | - | 66.2 ms | 1.2 MB |
| validate_graph | fan | 100000 | 99999 | skipped | - | 794.5 ms | 11.0 MB |
| validate_graph | layered | 100 | 270 | 30.7 ms | 1.2 MB | 1.3 ms | 25 kB |
| validate_graph | layered | 1000 | 2904 | 1.22 s | 113.1 MB | 19.2 ms | 247 kB |
| validate_graph | layered | 10000 | 29700 | > 30 s | - | 191.3 ms | 2.5 MB |
| validate_graph | dense | 100 | 2175 | 276.2 ms | 13.1 MB | 11.7 ms | 173 kB |
| validate_graph | dense | 1000 | 24675 | 8.75 s | - | 147.7 ms | 1.8 MB |
| validate_graph | dense | 10000 | 249675 | skipped | - | 1.52 s | 18.1 MB |
| validate_graph | parallel | 100 | 396 | 47.4 ms | 1.8 MB | 1.8 ms | 33 kB |
| validate_graph | parallel | 1000 | 3996 | 1.51 s | 159.2 MB | 32.9 ms | 315 kB |
| validate_graph | parallel | 10000 | 39996 | > 30 s | - | 269.0 ms | 3.4 MB |
| dagri_node | chain | 100 | 99 | 16.7 ms | 434 kB | 501 µs | 12 kB |
| dagri_node | chain | 1000 | 999 | 314.7 ms | 37.4 MB | 7.0 ms | 112 kB |
| dagri_node | chain | 10000 | 9999 | 21.00 s | - | 60.4 ms | 1.3 MB |
| dagri_node | chain | 100000 | 99999 | skipped | - | 482.9 ms | 11.8 MB |
| dagri_node | fan | 100 | 99 | 15.4 ms | 434 kB | 510 µs | 12 kB |
| dagri_node | fan | 1000 | 999 | 382.9 ms | 37.4 MB | 4.4 ms | 112 kB |
| dagri_node | fan | 10000 | 9999 | 14.78 s | - | 50.8 ms | 1.3 MB |
| dagri_node | fan | 100000 | 99999 | skipped | - | 787.7 ms | 11.8 MB |
| dagri_node | layered | 100 | 270 | 44.4 ms | 1.2 MB | 1.0 ms | 26 kB |
| dagri_node | layered | 1000 | 2904 | 987.5 ms | 113.1 MB | 16.8 ms | 255 kB |
| dagri_node | layered | 10000 | 29700 | > 30 s | - | 216.5 ms | 2.6 MB |
| dagri_node | dense | 100 | 2175 | 312.4 ms | 13.1 MB | 15.6 ms | 174 kB |
| dagri_node | dense | 1000 | 24675 | 7.39 s | - | 146.3 ms | 1.8 MB |
| dagri_node | dense | 10000 | 249675 | skipped | - | 1.73 s | 18.2 MB |
| dagri_node | parallel | 100 | 396 | 44.8 ms | 1.8 MB | 2.3 ms | 34 kB |
| dagri_node | parallel | 1000 | 3996 | 1.02 s | 159.2 MB | 22.3 ms | 323 kB |
| dagri_node | parallel | 10000 | 39996 | > 30 s | - | 279.4 ms | 3.5 MB |
| dagri_edge | chain | 100 | 99 | 14.3 ms | 434 kB | 519 µs | 12 kB |
| dagri_edge | chain | 1000 | 999 | 513.4 ms | 37.4 MB | 6.8 ms | 112 kB |
| dagri_edge | chain | 10000 | 9999 | 15.89 s | - | 51.3 ms | 1.3 MB |
| dagri_edge | chain | 100000 | 99999 | skipped | - | 1.21 s | 11.8 MB |
| dagri_edge | fan | 100 | 99 | 11.9 ms | 434 kB | 578 µs | 12 kB |
| dagri_edge | fan | 1000 | 999 | 203.2 ms | 37.4 MB | 4.6 ms | 112 kB |
| dagri_edge | fan | 10000 | 9999 | 14.36 s | - | 53.1 ms | 1.3 MB |
| dagri_edge | fan | 100000 | 99999 | skipped | - | 606.1 ms | 11.8 MB |
| dagri_edge | layered | 100 | 270 | 50.7 ms | 1.2 MB | 1.2 ms | 27 kB |
| dagri_edge | layered | 1000 | 2904 | 938.8 ms | 113.2 MB | 14.6 ms | 271 kB |
| dagri_edge | layered | 10000 | 29700 | > 30 s | - | 171.0 ms | 2.8 MB |
| dagri_edge | dense | 100 | 2175 | 353.0 ms | 13.1 MB | 11.1 ms | 191 kB |
| dagri_edge | dense | 1000 | 24675 | 6.87 s | - | 148.4 ms | 2.0 MB |
| dagri_edge | dense | 10000 | 249675 | skipped | - | 3.44 s | 20.1 MB |
| dagri_edge | parallel | 100 | 396 | 41.4 ms | 1.8 MB | 1.6 ms | 37 kB |
| dagri_edge | parallel | 1000 | 3996 | 1.72 s | 159.2 MB | 40.8 ms | 347 kB |
| dagri_edge | parallel | 10000 | 39996 | > 30 s | - | 298.1 ms | 3.8 MB |
| dagri_gate | chain | 100 | 99 | 13.7 ms | 433 kB | 545 µs | 11 kB |
| dagri_gate | chain | 1000 | 999 | 535.7 ms | 37.4 MB | 4.6 ms | 105 kB |
| dagri_gate | chain | 10000 | 9999 | 13.84 s | - | 63.9 ms | 1.2 MB |
| dagri_gate | chain | 100000 | 99999 | skipped | - | 1.49 s | 11.1 MB |
| dagri_gate | fan | 100 | 99 | 13.5 ms | 433 kB | 506 µs | 11 kB |
| dagri_gate | fan | 1000 | 999 | 312.4 ms | 37.4 MB | 7.2 ms | 105 kB |
| dagri_gate | fan | 10000 | 9999 | 20.38 s | - | 69.1 ms | 1.2 MB |
| dagri_gate | fan | 100000 | 99999 | skipped | - | 814.6 ms | 11.1 MB |
| dagri_gate | layered | 100 | 270 | 22.1 ms | 1.2 MB | 2.8 ms | 25 kB |
| dagri_gate | layered | 1000 | 2904 | 1.49 s | 113.1 MB | 23.7 ms | 250 kB |
| dagri_gate | layered | 10000 | 29700 | > 30 s | - | 180.6 ms | 2.6 MB |
| dagri_gate | dense | 100 | 2175 | 275.5 ms | 13.1 MB | 14.2 ms | 175 kB |
| dagri_gate | dense | 1000 | 24675 | 6.59 s | - | 144.0 ms | 1.9 MB |
| dagri_gate | dense | 10000 | 249675 | skipped | - | 1.75 s | 18.3 MB |
| dagri_gate | parallel | 100 | 396 | 41.9 ms | 1.8 MB | 1.5 ms | 34 kB |
| dagri_gate | parallel | 1000 | 3996 | 1.77 s | 159.2 MB | 30.7 ms | 319 kB |
| dagri_gate | parallel | 10000 | 39996 | > 30 s | - | 246.1 ms | 3.5 MB |
| dagri_nodes | chain | 100 | 99 | 9.1 ms | 433 kB | 546 µs | 11 kB |
| dagri_nodes | chain | 1000 | 999 | 553.6 ms | 37.4 MB | 4.8 ms | 104 kB |
| dagri_nodes | chain | 10000 | 9999 | 15.05 s | - | 82.4 ms | 1.2 MB |
| dagri_nodes | chain | 100000 | 99999 | skipped | - | 1.16 s | 11.0 MB |
| dagri_nodes | fan | 100 | 99 | 11.8 ms | 433 kB | 504 µs | 11 kB |
| dagri_nodes | fan | 1000 | 999 | 299.1 ms | 37.4 MB | 4.3 ms | 104 kB |
| dagri_nodes | fan | 10000 | 9999 | 15.04 s | - | 49.2 ms | 1.2 MB |
| dagri_nodes | fan | 100000 | 99999 | skipped | - | 614.4 ms | 11.0 MB |
| dagri_nodes | layered | 100 | 270 | 31.6 ms | 1.2 MB | 1.1 ms | 25 kB |
| dagri_nodes | layered | 1000 | 2904 | 652.0 ms | 113.1 MB | 19.2 ms | 247 kB |
| dagri_nodes | layered | 10000 | 29700 | > 30 s | - | 182.2 ms | 2.5 MB |
| dagri_nodes | dense | 100 | 2175 | 361.4 ms | 13.1 MB | 10.6 ms | 173 kB |
| dagri_nodes | dense | 1000 | 24675 | 7.30 s | - | 169.8 ms | 1.8 MB |
| dagri_nodes | dense | 10000 | 249675 | skipped | - | 1.65 s | 18.1 MB |
| dagri_nodes | parallel | 100 | 396 | 44.4 ms | 1.8 MB | 1.5 ms | 33 kB |
| dagri_nodes | parallel | 1000 | 3996 | 1.53 s | 159.2 MB | 33.0 ms | 315 kB |
| dagri_nodes | parallel | 10000 | 39996 | > 30 s | - | 210.5 ms | 3.4 MB |
| dagri_edges | chain | 100 | 99 | 13.5 ms | 433 kB | 544 µs | 11 kB |
| dagri_edges | chain | 1000 | 999 | 446.3 ms | 37.4 MB | 8.7 ms | 104 kB |
| dagri_edges | chain | 10000 | 9999 | 14.51 s | - | 61.1 ms | 1.2 MB |
| dagri_edges | chain | 100000 | 99999 | skipped | - | 895.6 ms | 11.0 MB |
| dagri_edges | fan | 100 | 99 | 12.8 ms | 433 kB | 572 µs | 11 kB |
| dagri_edges | fan | 1000 | 999 | 367.2 ms | 37.4 MB | 4.8 ms | 104 kB |
| dagri_edges | fan | 10000 | 9999 | 14.15 s | - | 61.3 ms | 1.2 MB |
| dagri_edges | fan | 100000 | 99999 | skipped | - | 661.9 ms | 11.0 MB |
| dagri_edges | layered | 100 | 270 | 22.0 ms | 1.2 MB | 996 µs | 25 kB |
| dagri_edges | layered | 1000 | 2904 | 1.03 s | 113.1 MB | 16.1 ms | 247 kB |
| dagri_edges | layered | 10000 | 29700 | > 30 s | - | 209.9 ms | 2.5 MB |
| dagri_edges | dense | 100 | 2175 | 246.5 ms | 13.1 MB | 10.2 ms | 173 kB |
| dagri_edges | dense | 1000 | 24675 | 7.07 s | - | 200.2 ms | 1.8 MB |
| dagri_edges | dense | 10000 | 249675 | skipped | - | 1.50 s | 18.1 MB |
| dagri_edges | parallel | 100 | 396 | 53.0 ms | 1.8 MB | 1.6 ms | 33 kB |
| dagri_edges | parallel | 1000 | 3996 | 1.91 s | 159.2 MB | 22.0 ms | 315 kB |
| dagri_edges | parallel | 10000 | 39996 | > 30 s | - | 303.2 ms | 3.4 MB |
| dagri_gates | chain | 100 | 99 | 13.9 ms | 433 kB | 473 µs | 11 kB |
| dagri_gates | chain | 1000 | 999 | 468.5 ms | 37.4 MB | 11.2 ms | 104 kB |
| dagri_gates | chain | 10000 | 9999 | 16.79 s | - | 65.3 ms | 1.2 MB |
| dagri_gates | chain | 100000 | 99999 | skipped | - | 790.1 ms | 11.0 MB |
| dagri_gates | fan | 100 | 99 | 11.1 ms | 433 kB | 563 µs | 11 kB |
| dagri_gates | fan | 1000 | 999 | 582.4 ms | 37.4 MB | 4.7 ms | 104 kB |
| dagri_gates | fan | 10000 | 9999 | 14.91 s | - | 66.5 ms | 1.2 MB |
| dagri_gates | fan | 100000 | 99999 | skipped | - | 650.2 ms | 11.0 MB |
| dagri_gates | layered | 100 | 270 | 26.0 ms | 1.2 MB | 1.0 ms | 25 kB |
| dagri_gates | layered | 1000 | 2904 | 1.17 s | 113.1 MB | 16.4 ms | 247 kB |
| dagri_gates | layered | 10000 | 29700 | > 30 s | - | 166.3 ms | 2.5 MB |
| dagri_gates | dense | 100 | 2175 | 250.8 ms | 13.1 MB | 10.3 ms | 173 kB |
| dagri_gates | dense | 1000 | 24675 | 7.49 s | - | 165.3 ms | 1.8 MB |
| dagri_gates | dense | 10000 | 249675 | skipped | - | 1.59 s | 18.1 MB |
| dagri_gates | parallel | 100 | 396 | 51.1 ms | 1.8 MB | 2.7 ms | 33 kB |
| dagri_gates | parallel | 1000 | 3996 | 1.76 s | 159.2 MB | 24.1 ms | 315 kB |
| dagri_gates | parallel | 10000 | 39996 | > 30 s | - | 242.5 ms | 3.4 MB |
| dagri_upstream | chain | 100 | 99 | 13.4 ms | 438 kB | 763 µs | 16 kB |
| dagri_upstream | chain | 1000 | 999 | 329.5 ms | 37.4 MB | 10.1 ms | 148 kB |
| dagri_upstream | chain | 10000 | 9999 | 14.33 s | - | 117.3 ms | 1.6 MB |
| dagri_upstream | chain | 100000 | 99999 | skipped | - | 856.5 ms | 15.4 MB |
| dagri_upstream | fan | 100 | 99 | 11.0 ms | 438 kB | 798 µs | 16 kB |
| dagri_upstream | fan | 1000 | 999 | 568.5 ms | 37.4 MB | 7.8 ms | 148 kB |
| dagri_upstream | fan | 10000 | 9999 | 15.33 s | - | 121.2 ms | 1.6 MB |
| dagri_upstream | fan | 100000 | 99999 | skipped | - | 1.37 s | 15.4 MB |
| dagri_upstream | layered | 100 | 270 | 32.5 ms | 1.2 MB | 2.8 ms | 36 kB |
| dagri_upstream | layered | 1000 | 2904 | 648.9 ms | 113.2 MB | 31.4 ms | 360 kB |
| dagri_upstream | layered | 10000 | 29700 | > 30 s | - | 368.9 ms | 3.7 MB |
| dagri_upstream | dense | 100 | 2175 | 265.4 ms | 13.2 MB | 20.1 ms | 254 kB |
| dagri_upstream | dense | 1000 | 24675 | 6.61 s | - | 302.0 ms | 2.7 MB |
| dagri_upstream | dense | 10000 | 249675 | skipped | - | 3.16 s | 27.2 MB |
| dagri_upstream | parallel | 100 | 396 | 52.7 ms | 1.8 MB | 3.2 ms | 49 kB |
| dagri_upstream | parallel | 1000 | 3996 | 1.18 s | 159.3 MB | 50.4 ms | 468 kB |
| dagri_upstream | parallel | 10000 | 39996 | > 30 s | - | 432.6 ms | 5.0 MB |
| dagri_downstream | chain | 100 | 99 | 14.8 ms | 438 kB | 1.6 ms | 16 kB |
| dagri_downstream | chain | 1000 | 999 | 370.1 ms | 37.4 MB | 11.3 ms | 148 kB |
| dagri_downstream | chain | 10000 | 9999 | 15.44 s | - | 122.9 ms | 1.6 MB |
| dagri_downstream | chain | 100000 | 99999 | skipped | - | 1.07 s | 15.4 MB |
| dagri_downstream | fan | 100 | 99 | 10.5 ms | 443 kB | 942 µs | 21 kB |
| dagri_downstream | fan | 1000 | 999 | 636.9 ms | 37.5 MB | 13.1 ms | 197 kB |
| dagri_downstream | fan | 10000 | 9999 | 15.91 s | - | 133.3 ms | 2.1 MB |
| dagri_downstream | fan | 100000 | 99999 | skipped | - | 2.56 s | 20.4 MB |
| dagri_downstream | layered | 100 | 270 | 37.1 ms | 1.2 MB | 1.9 ms | 36 kB |
| dagri_downstream | layered | 1000 | 2904 | 1.60 s | 113.2 MB | 30.2 ms | 360 kB |
| dagri_downstream | layered | 10000 | 29700 | > 30 s | - | 348.6 ms | 3.7 MB |
| dagri_downstream | dense | 100 | 2175 | 243.0 ms | 13.2 MB | 21.3 ms | 256 kB |
| dagri_downstream | dense | 1000 | 24675 | 6.92 s | - | 286.2 ms | 2.7 MB |
| dagri_downstream | dense | 10000 | 249675 | skipped | - | 3.14 s | 27.2 MB |
| dagri_downstream | parallel | 100 | 396 | 47.1 ms | 1.8 MB | 2.7 ms | 49 kB |
| dagri_downstream | parallel | 1000 | 3996 | 852.3 ms | 159.3 MB | 50.5 ms | 468 kB |
| dagri_downstream | parallel | 10000 | 39996 | > 30 s | - | 391.8 ms | 5.0 MB |
| dagri_incoming_edges | chain | 100 | 99 | 10.9 ms | 438 kB | 897 µs | 16 kB |
| dagri_incoming_edges | chain | 1000 | 999 | 387.7 ms | 37.4 MB | 11.5 ms | 148 kB |
| dagri_incoming_edges | chain | 10000 | 9999 | 15.28 s | - | 106.9 ms | 1.6 MB |
| dagri_incoming_edges | chain | 100000 | 99999 | skipped | - | 1.16 s | 15.4 MB |
| dagri_incoming_edges | fan | 100 | 99 | 10.3 ms | 438 kB | 924 µs | 16 kB |
| dagri_incoming_edges | fan | 1000 | 999 | 532.4 ms | 37.4 MB | 11.6 ms | 148 kB |
| dagri_incoming_edges | fan | 10000 | 9999 | 20.02 s | - | 155.5 ms | 1.6 MB |
| dagri_incoming_edges | fan | 100000 | 99999 | skipped | - | 1.68 s | 15.4 MB |
| dagri_incoming_edges | layered | 100 | 270 | 37.1 ms | 1.2 MB | 2.1 ms | 36 kB |
| dagri_incoming_edges | layered | 1000 | 2904 | 1.12 s | 113.2 MB | 26.7 ms | 360 kB |
| dagri_incoming_edges | layered | 10000 | 29700 | > 30 s | - | 269.8 ms | 3.7 MB |
| dagri_incoming_edges | dense | 100 | 2175 | 336.3 ms | 13.2 MB | 23.8 ms | 253 kB |
| dagri_incoming_edges | dense | 1000 | 24675 | 6.85 s | - | 265.3 ms | 2.7 MB |
| dagri_incoming_edges | dense | 10000 | 249675 | skipped | - | 3.46 s | 27.2 MB |
| dagri_incoming_edges | parallel | 100 | 396 | 59.4 ms | 1.8 MB | 4.4 ms | 49 kB |
| dagri_incoming_edges | parallel | 1000 | 3996 | 1.49 s | 159.3 MB | 49.5 ms | 468 kB |
| dagri_incoming_edges | parallel | 10000 | 39996 | > 30 s | - | 376.6 ms | 5.0 MB |
| dagri_outgoing_edges | chain | 100 | 99 | 11.3 ms | 438 kB | 789 µs | 16 kB |
| dagri_outgoing_edges | chain | 1000 | 999 | 313.8 ms | 37.4 MB | 12.6 ms | 148 kB |
| dagri_outgoing_edges | chain | 10000 | 9999 | 14.74 s | - | 112.0 ms | 1.6 MB |
| dagri_outgoing_edges | chain | 100000 | 99999 | skipped | - | 1.35 s | 15.4 MB |
| dagri_outgoing_edges | fan | 100 | 99 | 23.4 ms | 440 kB | 836 µs | 18 kB |
| dagri_outgoing_edges | fan | 1000 | 999 | 235.2 ms | 37.5 MB | 9.3 ms | 168 kB |
| dagri_outgoing_edges | fan | 10000 | 9999 | 19.01 s | - | 94.2 ms | 1.8 MB |
| dagri_outgoing_edges | fan | 100000 | 99999 | skipped | - | 989.5 ms | 17.4 MB |
| dagri_outgoing_edges | layered | 100 | 270 | 48.0 ms | 1.2 MB | 2.1 ms | 36 kB |
| dagri_outgoing_edges | layered | 1000 | 2904 | 2.41 s | 113.2 MB | 34.0 ms | 360 kB |
| dagri_outgoing_edges | layered | 10000 | 29700 | > 30 s | - | 288.7 ms | 3.7 MB |
| dagri_outgoing_edges | dense | 100 | 2175 | 341.1 ms | 13.2 MB | 23.7 ms | 254 kB |
| dagri_outgoing_edges | dense | 1000 | 24675 | 8.31 s | - | 217.3 ms | 2.7 MB |
| dagri_outgoing_edges | dense | 10000 | 249675 | skipped | - | 2.79 s | 27.2 MB |
| dagri_outgoing_edges | parallel | 100 | 396 | 41.9 ms | 1.8 MB | 4.1 ms | 49 kB |
| dagri_outgoing_edges | parallel | 1000 | 3996 | 1.30 s | 159.3 MB | 62.3 ms | 468 kB |
| dagri_outgoing_edges | parallel | 10000 | 39996 | > 30 s | - | 327.8 ms | 5.0 MB |
| dagri_ancestors | chain | 100 | 99 | 37.7 ms | 955 kB | 1.4 ms | 46 kB |
| dagri_ancestors | chain | 1000 | 999 | 1.16 s | 82.9 MB | 15.3 ms | 421 kB |
| dagri_ancestors | chain | 10000 | 9999 | > 30 s | - | 140.8 ms | 4.6 MB |
| dagri_ancestors | chain | 100000 | 99999 | skipped | - | 2.10 s | 43.6 MB |
| dagri_ancestors | fan | 100 | 99 | 22.1 ms | 1.1 MB | 2.1 ms | 44 kB |
| dagri_ancestors | fan | 1000 | 999 | 1.70 s | 94.4 MB | 12.4 ms | 405 kB |
| dagri_ancestors | fan | 10000 | 9999 | > 30 s | - | 131.3 ms | 4.4 MB |
| dagri_ancestors | fan | 100000 | 99999 | skipped | - | 1.43 s | 42.0 MB |
| dagri_ancestors | layered | 100 | 270 | 102.1 ms | 2.7 MB | 3.3 ms | 98 kB |
| dagri_ancestors | layered | 1000 | 2904 | 6.37 s | - | 37.3 ms | 971 kB |
| dagri_ancestors | layered | 10000 | 29700 | skipped | - | 305.5 ms | 9.8 MB |
| dagri_ancestors | dense | 100 | 2175 | 688.3 ms | 63.4 MB | 24.6 ms | 664 kB |
| dagri_ancestors | dense | 1000 | 24675 | 28.61 s | - | 339.1 ms | 7.0 MB |
| dagri_ancestors | dense | 10000 | 249675 | skipped | - | 4.03 s | 68.9 MB |
| dagri_ancestors | parallel | 100 | 396 | 101.2 ms | 3.7 MB | 9.7 ms | 119 kB |
| dagri_ancestors | parallel | 1000 | 3996 | 2.68 s | 326.5 MB | 57.9 ms | 1.1 MB |
| dagri_ancestors | parallel | 10000 | 39996 | > 30 s | - | 507.9 ms | 12.1 MB |
| dagri_descendants | chain | 100 | 99 | 23.9 ms | 955 kB | 1.5 ms | 46 kB |
| dagri_descendants | chain | 1000 | 999 | 1.03 s | 82.9 MB | 13.6 ms | 421 kB |
| dagri_descendants | chain | 10000 | 9999 | > 30 s | - | 133.6 ms | 4.6 MB |
| dagri_descendants | chain | 100000 | 99999 | skipped | - | 1.55 s | 43.6 MB |
| dagri_descendants | fan | 100 | 99 | 27.7 ms | 1.3 MB | 1.4 ms | 46 kB |
| dagri_descendants | fan | 1000 | 999 | 1.58 s | 116.7 MB | 16.5 ms | 421 kB |
| dagri_descendants | fan | 10000 | 9999 | > 30 s | - | 133.8 ms | 4.6 MB |
| dagri_descendants | fan | 100000 | 99999 | skipped | - | 1.48 s | 43.6 MB |
| dagri_descendants | layered | 100 | 270 | 75.7 ms | 2.4 MB | 3.6 ms | 97 kB |
| dagri_descendants | layered | 1000 | 2904 | 5.01 s | - | 55.3 ms | 972 kB |
| dagri_descendants | layered | 10000 | 29700 | skipped | - | 318.6 ms | 9.8 MB |
| dagri_descendants | dense | 100 | 2175 | 3.95 s | 77.2 MB | 25.7 ms | 664 kB |
| dagri_descendants | dense | 1000 | 24675 | > 30 s | - | 345.2 ms | 7.0 MB |
| dagri_descendants | dense | 10000 | 249675 | skipped | - | 5.05 s | - |
| dagri_descendants | parallel | 100 | 396 | 92.7 ms | 3.7 MB | 7.5 ms | 119 kB |
| dagri_descendants | parallel | 1000 | 3996 | 2.52 s | 326.5 MB | 65.4 ms | 1.1 MB |
| dagri_descendants | parallel | 10000 | 39996 | > 30 s | - | 485.7 ms | 12.1 MB |
| dagri_has_path | chain | 100 | 99 | 41.5 ms | 957 kB | 1.5 ms | 47 kB |
| dagri_has_path | chain | 1000 | 999 | 728.9 ms | 82.9 MB | 12.6 ms | 433 kB |
| dagri_has_path | chain | 10000 | 9999 | > 30 s | - | 124.2 ms | 4.7 MB |
| dagri_has_path | chain | 100000 | 99999 | skipped | - | 1.86 s | 44.8 MB |
| dagri_has_path | fan | 100 | 99 | 31.9 ms | 1.3 MB | 1.2 ms | 47 kB |
| dagri_has_path | fan | 1000 | 999 | 1.49 s | 116.7 MB | 12.0 ms | 433 kB |
| dagri_has_path | fan | 10000 | 9999 | > 30 s | - | 158.9 ms | 4.7 MB |
| dagri_has_path | fan | 100000 | 99999 | skipped | - | 1.70 s | 44.8 MB |
| dagri_has_path | layered | 100 | 270 | 60.1 ms | 2.4 MB | 4.6 ms | 99 kB |
| dagri_has_path | layered | 1000 | 2904 | 2.11 s | 246.6 MB | 41.7 ms | 984 kB |
| dagri_has_path | layered | 10000 | 29700 | > 30 s | - | 360.6 ms | 9.9 MB |
| dagri_has_path | dense | 100 | 2175 | 2.88 s | 77.2 MB | 29.3 ms | 665 kB |
| dagri_has_path | dense | 1000 | 24675 | > 30 s | - | 305.5 ms | 7.0 MB |
| dagri_has_path | dense | 10000 | 249675 | skipped | - | 3.80 s | 69.0 MB |
| dagri_has_path | parallel | 100 | 396 | 98.9 ms | 3.7 MB | 6.9 ms | 120 kB |
| dagri_has_path | parallel | 1000 | 3996 | 2.11 s | 326.5 MB | 64.9 ms | 1.1 MB |
| dagri_has_path | parallel | 10000 | 39996 | > 30 s | - | 566.0 ms | 12.2 MB |
| dagri_roots | chain | 100 | 99 | 10.9 ms | 445 kB | 829 µs | 23 kB |
| dagri_roots | chain | 1000 | 999 | 179.8 ms | 37.5 MB | 7.1 ms | 209 kB |
| dagri_roots | chain | 10000 | 9999 | 18.42 s | - | 103.9 ms | 2.4 MB |
| dagri_roots | chain | 100000 | 99999 | skipped | - | 1.21 s | 22.4 MB |
| dagri_roots | fan | 100 | 99 | 12.5 ms | 445 kB | 741 µs | 23 kB |
| dagri_roots | fan | 1000 | 999 | 312.8 ms | 37.5 MB | 7.2 ms | 209 kB |
| dagri_roots | fan | 10000 | 9999 | 21.37 s | - | 96.7 ms | 2.4 MB |
| dagri_roots | fan | 100000 | 99999 | skipped | - | 1.33 s | 22.4 MB |
| dagri_roots | layered | 100 | 270 | 35.6 ms | 1.2 MB | 2.6 ms | 42 kB |
| dagri_roots | layered | 1000 | 2904 | 834.0 ms | 113.3 MB | 22.4 ms | 400 kB |
| dagri_roots | layered | 10000 | 29700 | > 30 s | - | 229.4 ms | 4.1 MB |
| dagri_roots | dense | 100 | 2175 | 788.3 ms | 13.2 MB | 33.1 ms | 242 kB |
| dagri_roots | dense | 1000 | 24675 | 8.86 s | - | 217.7 ms | 2.5 MB |
| dagri_roots | dense | 10000 | 249675 | skipped | - | 2.64 s | 24.2 MB |
| dagri_roots | parallel | 100 | 396 | 50.3 ms | 1.8 MB | 2.6 ms | 52 kB |
| dagri_roots | parallel | 1000 | 3996 | 750.0 ms | 159.3 MB | 34.9 ms | 481 kB |
| dagri_roots | parallel | 10000 | 39996 | > 30 s | - | 328.7 ms | 5.4 MB |
| dagri_leaves | chain | 100 | 99 | 12.3 ms | 445 kB | 684 µs | 23 kB |
| dagri_leaves | chain | 1000 | 999 | 221.9 ms | 37.5 MB | 11.1 ms | 209 kB |
| dagri_leaves | chain | 10000 | 9999 | 15.56 s | - | 94.5 ms | 2.4 MB |
| dagri_leaves | chain | 100000 | 99999 | skipped | - | 1.27 s | 22.4 MB |
| dagri_leaves | fan | 100 | 99 | 15.4 ms | 441 kB | 828 µs | 20 kB |
| dagri_leaves | fan | 1000 | 999 | 539.1 ms | 37.5 MB | 11.9 ms | 177 kB |
| dagri_leaves | fan | 10000 | 9999 | 18.25 s | - | 137.6 ms | 2.0 MB |
| dagri_leaves | fan | 100000 | 99999 | skipped | - | 1.04 s | 18.7 MB |
| dagri_leaves | layered | 100 | 270 | 43.7 ms | 1.2 MB | 1.7 ms | 42 kB |
| dagri_leaves | layered | 1000 | 2904 | 740.3 ms | 113.3 MB | 35.5 ms | 399 kB |
| dagri_leaves | layered | 10000 | 29700 | > 30 s | - | 245.4 ms | 4.1 MB |
| dagri_leaves | dense | 100 | 2175 | 538.7 ms | 13.2 MB | 20.0 ms | 242 kB |
| dagri_leaves | dense | 1000 | 24675 | 8.44 s | - | 229.5 ms | 2.5 MB |
| dagri_leaves | dense | 10000 | 249675 | skipped | - | 2.54 s | 24.2 MB |
| dagri_leaves | parallel | 100 | 396 | 37.3 ms | 1.8 MB | 2.9 ms | 52 kB |
| dagri_leaves | parallel | 1000 | 3996 | 719.2 ms | 159.3 MB | 41.2 ms | 481 kB |
| dagri_leaves | parallel | 10000 | 39996 | > 30 s | - | 299.7 ms | 5.4 MB |
| dagri_topo_order | chain | 100 | 99 | 21.0 ms | 1.1 MB | 1.6 ms | 54 kB |
| dagri_topo_order | chain | 1000 | 999 | 1.02 s | 95.0 MB | 22.6 ms | 494 kB |
| dagri_topo_order | chain | 10000 | 9999 | > 30 s | - | 138.3 ms | 5.3 MB |
| dagri_topo_order | chain | 100000 | 99999 | skipped | - | 2.07 s | 51.0 MB |
| dagri_topo_order | fan | 100 | 99 | 22.3 ms | 1.4 MB | 1.6 ms | 54 kB |
| dagri_topo_order | fan | 1000 | 999 | 827.3 ms | 128.9 MB | 23.9 ms | 494 kB |
| dagri_topo_order | fan | 10000 | 9999 | > 30 s | - | 137.9 ms | 5.3 MB |
| dagri_topo_order | fan | 100000 | 99999 | skipped | - | 1.34 s | 51.0 MB |
| dagri_topo_order | layered | 100 | 270 | 92.2 ms | 2.9 MB | 3.6 ms | 112 kB |
| dagri_topo_order | layered | 1000 | 2904 | 2.64 s | 270.0 MB | 39.6 ms | 1.1 MB |
| dagri_topo_order | layered | 10000 | 29700 | > 30 s | - | 314.3 ms | 11.1 MB |
| dagri_topo_order | dense | 100 | 2175 | 2.02 s | 30.5 MB | 39.5 ms | 730 kB |
| dagri_topo_order | dense | 1000 | 24675 | > 30 s | - | 293.4 ms | 7.8 MB |
| dagri_topo_order | dense | 10000 | 249675 | skipped | - | 4.15 s | 76.4 MB |
| dagri_topo_order | parallel | 100 | 396 | 116.2 ms | 3.9 MB | 9.3 ms | 127 kB |
| dagri_topo_order | parallel | 1000 | 3996 | 2.78 s | 338.6 MB | 50.0 ms | 1.2 MB |
| dagri_topo_order | parallel | 10000 | 39996 | > 30 s | - | 442.7 ms | 12.9 MB |
| dagri_topo_order_subset | chain | 100 | 99 | 33.2 ms | 939 kB | 1.6 ms | 60 kB |
| dagri_topo_order_subset | chain | 1000 | 999 | 1.03 s | 80.0 MB | 13.4 ms | 542 kB |
| dagri_topo_order_subset | chain | 10000 | 9999 | > 30 s | - | 116.4 ms | 6.0 MB |
| dagri_topo_order_subset | chain | 100000 | 99999 | skipped | - | 3.00 s | 56.4 MB |
| dagri_topo_order_subset | fan | 100 | 99 | 21.9 ms | 1.2 MB | 4.3 ms | 60 kB |
| dagri_topo_order_subset | fan | 1000 | 999 | 562.8 ms | 105.2 MB | 14.3 ms | 542 kB |
| dagri_topo_order_subset | fan | 10000 | 9999 | > 30 s | - | 154.2 ms | 6.0 MB |
| dagri_topo_order_subset | fan | 100000 | 99999 | skipped | - | 1.60 s | 56.4 MB |
| dagri_topo_order_subset | layered | 100 | 270 | 70.9 ms | 2.6 MB | 3.4 ms | 117 kB |
| dagri_topo_order_subset | layered | 1000 | 2904 | 2.54 s | 237.6 MB | 44.7 ms | 1.1 MB |
| dagri_topo_order_subset | layered | 10000 | 29700 | > 30 s | - | 420.2 ms | 11.6 MB |
| dagri_topo_order_subset | dense | 100 | 2175 | 657.2 ms | 29.2 MB | 28.9 ms | 727 kB |
| dagri_topo_order_subset | dense | 1000 | 24675 | > 30 s | - | 309.6 ms | 7.7 MB |
| dagri_topo_order_subset | dense | 10000 | 249675 | skipped | - | 3.63 s | 76.0 MB |
| dagri_topo_order_subset | parallel | 100 | 396 | 110.1 ms | 3.7 MB | 4.5 ms | 133 kB |
| dagri_topo_order_subset | parallel | 1000 | 3996 | 2.72 s | 323.6 MB | 54.6 ms | 1.2 MB |
| dagri_topo_order_subset | parallel | 10000 | 39996 | > 30 s | - | 471.9 ms | 13.5 MB |
| dagri_topo_order_cycle | chain | 100 | 99 | 2.42 s | 27.8 MB | 12.9 ms | 78 kB |
| dagri_topo_order_cycle | chain | 1000 | 999 | > 30 s | - | 23.6 ms | 576 kB |
| dagri_topo_order_cycle | chain | 10000 | 9999 | skipped | - | 179.2 ms | 6.0 MB |
| dagri_topo_order_cycle | chain | 100000 | 99999 | skipped | - | 2.01 s | 57.4 MB |
| dagri_topo_order_cycle | fan | 100 | 99 | 45.1 ms | 1.5 MB | 13.5 ms | 77 kB |
| dagri_topo_order_cycle | fan | 1000 | 999 | 1.23 s | 123.4 MB | 28.8 ms | 572 kB |
| dagri_topo_order_cycle | fan | 10000 | 9999 | > 30 s | - | 236.0 ms | 6.0 MB |
| dagri_topo_order_cycle | fan | 100000 | 99999 | skipped | - | 2.14 s | 57.0 MB |
| dagri_topo_order_cycle | layered | 100 | 270 | 196.9 ms | 4.3 MB | 17.3 ms | 136 kB |
| dagri_topo_order_cycle | layered | 1000 | 2904 | 9.28 s | - | 57.0 ms | 1.2 MB |
| dagri_topo_order_cycle | layered | 10000 | 29700 | skipped | - | 392.4 ms | 11.8 MB |
| dagri_topo_order_cycle | dense | 100 | 2175 | 1.41 s | 33.9 MB | 65.3 ms | 762 kB |
| dagri_topo_order_cycle | dense | 1000 | 24675 | > 30 s | - | 382.6 ms | 7.9 MB |
| dagri_topo_order_cycle | dense | 10000 | 249675 | skipped | - | 4.07 s | 78.0 MB |
| dagri_topo_order_cycle | parallel | 100 | 396 | 1.98 s | 30.5 MB | 18.8 ms | 153 kB |
| dagri_topo_order_cycle | parallel | 1000 | 3996 | > 30 s | - | 89.4 ms | 1.3 MB |
| dagri_topo_order_cycle | parallel | 10000 | 39996 | skipped | - | 659.6 ms | 13.8 MB |
| dagri_recompute_state | chain | 100 | 99 | 38.4 ms | 1.1 MB | 2.4 ms | 58 kB |
| dagri_recompute_state | chain | 1000 | 999 | 1.83 s | 95.1 MB | 25.1 ms | 535 kB |
| dagri_recompute_state | chain | 10000 | 9999 | > 30 s | - | 223.8 ms | 5.7 MB |
| dagri_recompute_state | chain | 100000 | 99999 | skipped | - | 3.00 s | 55.1 MB |
| dagri_recompute_state | fan | 100 | 99 | 54.6 ms | 1.4 MB | 2.1 ms | 58 kB |
| dagri_recompute_state | fan | 1000 | 999 | 1.06 s | 128.9 MB | 21.4 ms | 535 kB |
| dagri_recompute_state | fan | 10000 | 9999 | > 30 s | - | 214.2 ms | 5.7 MB |
| dagri_recompute_state | fan | 100000 | 99999 | skipped | - | 2.67 s | 55.1 MB |
| dagri_recompute_state | layered | 100 | 270 | 108.4 ms | 2.9 MB | 5.3 ms | 121 kB |
| dagri_recompute_state | layered | 1000 | 2904 | 2.22 s | 324.4 MB | 59.1 ms | 1.2 MB |
| dagri_recompute_state | layered | 10000 | 29700 | > 30 s | - | 402.4 ms | 12.1 MB |
| dagri_recompute_state | dense | 100 | 2175 | 1.20 s | 35.5 MB | 48.9 ms | 794 kB |
| dagri_recompute_state | dense | 1000 | 24675 | > 30 s | - | 377.3 ms | 8.5 MB |
| dagri_recompute_state | dense | 10000 | 249675 | skipped | - | 5.21 s | - |
| dagri_recompute_state | parallel | 100 | 396 | 145.6 ms | 3.9 MB | 4.2 ms | 140 kB |
| dagri_recompute_state | parallel | 1000 | 3996 | 2.79 s | 403.4 MB | 72.7 ms | 1.3 MB |
| dagri_recompute_state | parallel | 10000 | 39996 | > 30 s | - | 703.4 ms | 14.1 MB |
| dagri_eligible | chain | 100 | 99 | 14.7 ms | 435 kB | 1.1 ms | 13 kB |
| dagri_eligible | chain | 1000 | 999 | 657.8 ms | 37.4 MB | 11.8 ms | 120 kB |
| dagri_eligible | chain | 10000 | 9999 | 28.84 s | - | 110.7 ms | 1.3 MB |
| dagri_eligible | chain | 100000 | 99999 | skipped | - | 1.34 s | 12.6 MB |
| dagri_eligible | fan | 100 | 99 | 9.1 ms | 435 kB | 1.0 ms | 13 kB |
| dagri_eligible | fan | 1000 | 999 | 247.4 ms | 37.4 MB | 11.0 ms | 120 kB |
| dagri_eligible | fan | 10000 | 9999 | 20.72 s | - | 120.9 ms | 1.3 MB |
| dagri_eligible | fan | 100000 | 99999 | skipped | - | 1.02 s | 12.6 MB |
| dagri_eligible | layered | 100 | 270 | 26.8 ms | 1.2 MB | 2.8 ms | 27 kB |
| dagri_eligible | layered | 1000 | 2904 | 715.2 ms | 113.1 MB | 24.1 ms | 264 kB |
| dagri_eligible | layered | 10000 | 29700 | > 30 s | - | 198.7 ms | 2.7 MB |
| dagri_eligible | dense | 100 | 2175 | 496.6 ms | 13.1 MB | 12.2 ms | 175 kB |
| dagri_eligible | dense | 1000 | 24675 | 6.91 s | - | 145.5 ms | 1.9 MB |
| dagri_eligible | dense | 10000 | 249675 | skipped | - | 1.56 s | 18.3 MB |
| dagri_eligible | parallel | 100 | 396 | 47.9 ms | 1.8 MB | 2.8 ms | 35 kB |
| dagri_eligible | parallel | 1000 | 3996 | 1.10 s | 159.2 MB | 23.5 ms | 332 kB |
| dagri_eligible | parallel | 10000 | 39996 | > 30 s | - | 221.2 ms | 3.6 MB |
| dagri_blocked | chain | 100 | 99 | 20.7 ms | 438 kB | 1.0 ms | 16 kB |
| dagri_blocked | chain | 1000 | 999 | 496.1 ms | 37.4 MB | 9.2 ms | 150 kB |
| dagri_blocked | chain | 10000 | 9999 | 16.75 s | - | 134.9 ms | 1.6 MB |
| dagri_blocked | chain | 100000 | 99999 | skipped | - | 1.56 s | 15.5 MB |
| dagri_blocked | fan | 100 | 99 | 15.0 ms | 438 kB | 1.0 ms | 16 kB |
| dagri_blocked | fan | 1000 | 999 | 317.7 ms | 37.4 MB | 13.0 ms | 150 kB |
| dagri_blocked | fan | 10000 | 9999 | 17.86 s | - | 130.0 ms | 1.6 MB |
| dagri_blocked | fan | 100000 | 99999 | skipped | - | 1.14 s | 15.5 MB |
| dagri_blocked | layered | 100 | 270 | 29.3 ms | 1.2 MB | 3.6 ms | 30 kB |
| dagri_blocked | layered | 1000 | 2904 | 618.4 ms | 113.2 MB | 19.1 ms | 293 kB |
| dagri_blocked | layered | 10000 | 29700 | > 30 s | - | 294.2 ms | 3.0 MB |
| dagri_blocked | dense | 100 | 2175 | 905.8 ms | 13.1 MB | 16.6 ms | 178 kB |
| dagri_blocked | dense | 1000 | 24675 | 7.05 s | - | 163.8 ms | 1.9 MB |
| dagri_blocked | dense | 10000 | 249675 | skipped | - | 2.10 s | 18.6 MB |
| dagri_blocked | parallel | 100 | 396 | 73.3 ms | 1.8 MB | 3.5 ms | 38 kB |
| dagri_blocked | parallel | 1000 | 3996 | 930.2 ms | 159.2 MB | 29.9 ms | 361 kB |
| dagri_blocked | parallel | 10000 | 39996 | > 30 s | - | 258.0 ms | 3.9 MB |
| dagri_terminal | chain | 100 | 99 | 84.8 ms | 1.6 MB | 1.4 ms | 52 kB |
| dagri_terminal | chain | 1000 | 999 | 1.79 s | 140.6 MB | 13.7 ms | 474 kB |
| dagri_terminal | chain | 10000 | 9999 | > 30 s | - | 147.0 ms | 5.1 MB |
| dagri_terminal | chain | 100000 | 99999 | skipped | - | 2.19 s | 49.0 MB |
| dagri_terminal | fan | 100 | 99 | 63.7 ms | 1.8 MB | 1.3 ms | 55 kB |
| dagri_terminal | fan | 1000 | 999 | 2.25 s | 156.3 MB | 10.8 ms | 507 kB |
| dagri_terminal | fan | 10000 | 9999 | > 30 s | - | 208.1 ms | 5.5 MB |
| dagri_terminal | fan | 100000 | 99999 | skipped | - | 2.05 s | 52.5 MB |
| dagri_terminal | layered | 100 | 270 | 112.6 ms | 4.0 MB | 2.8 ms | 108 kB |
| dagri_terminal | layered | 1000 | 2904 | 2.70 s | 373.9 MB | 34.4 ms | 1.1 MB |
| dagri_terminal | layered | 10000 | 29700 | > 30 s | - | 349.5 ms | 10.8 MB |
| dagri_terminal | dense | 100 | 2175 | 2.31 s | 42.0 MB | 29.4 ms | 711 kB |
| dagri_terminal | dense | 1000 | 24675 | > 30 s | - | 448.4 ms | 7.6 MB |
| dagri_terminal | dense | 10000 | 249675 | skipped | - | 3.97 s | 74.3 MB |
| dagri_terminal | parallel | 100 | 396 | 208.9 ms | 5.8 MB | 4.6 ms | 125 kB |
| dagri_terminal | parallel | 1000 | 3996 | 4.67 s | 505.9 MB | 54.2 ms | 1.2 MB |
| dagri_terminal | parallel | 10000 | 39996 | > 30 s | - | 576.8 ms | 12.7 MB |
| dagri_terminal_targets | chain | 100 | 99 | 87.1 ms | 2.4 MB | 1.6 ms | 60 kB |
| dagri_terminal_targets | chain | 1000 | 999 | 2.03 s | 221.1 MB | 11.2 ms | 551 kB |
| dagri_terminal_targets | chain | 10000 | 9999 | > 30 s | - | 227.3 ms | 6.1 MB |
| dagri_terminal_targets | chain | 100000 | 99999 | skipped | - | 3.61 s | 57.4 MB |
| dagri_terminal_targets | fan | 100 | 99 | 72.2 ms | 1.5 MB | 1.5 ms | 55 kB |
| dagri_terminal_targets | fan | 1000 | 999 | 1.87 s | 131.9 MB | 13.4 ms | 503 kB |
| dagri_terminal_targets | fan | 10000 | 9999 | > 30 s | - | 187.6 ms | 5.6 MB |
| dagri_terminal_targets | fan | 100000 | 99999 | skipped | - | 1.87 s | 52.6 MB |
| dagri_terminal_targets | layered | 100 | 270 | 168.8 ms | 6.3 MB | 3.2 ms | 117 kB |
| dagri_terminal_targets | layered | 1000 | 2904 | 3.36 s | 561.3 MB | 40.2 ms | 1.1 MB |
| dagri_terminal_targets | layered | 10000 | 29700 | > 30 s | - | 337.7 ms | 11.6 MB |
| dagri_terminal_targets | dense | 100 | 2175 | 2.20 s | 379.1 MB | 28.7 ms | 720 kB |
| dagri_terminal_targets | dense | 1000 | 24675 | > 30 s | - | 367.7 ms | 7.6 MB |
| dagri_terminal_targets | dense | 10000 | 249675 | skipped | - | 4.17 s | 74.9 MB |
| dagri_terminal_targets | parallel | 100 | 396 | 278.3 ms | 6.6 MB | 4.5 ms | 134 kB |
| dagri_terminal_targets | parallel | 1000 | 3996 | 4.31 s | 586.4 MB | 51.3 ms | 1.2 MB |
| dagri_terminal_targets | parallel | 10000 | 39996 | > 30 s | - | 432.1 ms | 13.6 MB |
| dagri_plan | chain | 100 | 99 | 250.3 ms | 7.0 MB | 6.9 ms | 134 kB |
| dagri_plan | chain | 1000 | 999 | 19.77 s | - | 76.4 ms | 1.2 MB |
| dagri_plan | chain | 10000 | 9999 | skipped | - | 885.3 ms | 13.3 MB |
| dagri_plan | chain | 100000 | 99999 | skipped | - | 9.67 s | - |
| dagri_plan | fan | 100 | 99 | 191.3 ms | 4.6 MB | 7.0 ms | 131 kB |
| dagri_plan | fan | 1000 | 999 | 6.42 s | - | 62.8 ms | 1.2 MB |
| dagri_plan | fan | 10000 | 9999 | skipped | - | 801.7 ms | 13.0 MB |
| dagri_plan | fan | 100000 | 99999 | skipped | - | 8.93 s | - |
| dagri_plan | layered | 100 | 270 | 746.9 ms | 17.0 MB | 11.4 ms | 210 kB |
| dagri_plan | layered | 1000 | 2904 | > 30 s | - | 98.4 ms | 2.0 MB |
| dagri_plan | layered | 10000 | 29700 | skipped | - | 1.12 s | 20.9 MB |
| dagri_plan | dense | 100 | 2175 | 5.16 s | - | 37.1 ms | 1.1 MB |
| dagri_plan | dense | 1000 | 24675 | skipped | - | 490.0 ms | 11.1 MB |
| dagri_plan | dense | 10000 | 249675 | skipped | - | 4.04 s | 110.4 MB |
| dagri_plan | parallel | 100 | 396 | 1.38 s | 16.7 MB | 10.8 ms | 224 kB |
| dagri_plan | parallel | 1000 | 3996 | 23.75 s | - | 117.5 ms | 2.1 MB |
| dagri_plan | parallel | 10000 | 39996 | skipped | - | 1.56 s | 22.5 MB |
| dagri_plan_targets_holds | chain | 100 | 99 | 244.2 ms | 8.2 MB | 11.1 ms | 160 kB |
| dagri_plan_targets_holds | chain | 1000 | 999 | 21.22 s | - | 94.2 ms | 1.5 MB |
| dagri_plan_targets_holds | chain | 10000 | 9999 | skipped | - | 971.0 ms | 15.9 MB |
| dagri_plan_targets_holds | chain | 100000 | 99999 | skipped | - | 10.00 s | - |
| dagri_plan_targets_holds | fan | 100 | 99 | 109.1 ms | 3.6 MB | 4.7 ms | 104 kB |
| dagri_plan_targets_holds | fan | 1000 | 999 | 2.64 s | 316.1 MB | 34.4 ms | 948 kB |
| dagri_plan_targets_holds | fan | 10000 | 9999 | > 30 s | - | 371.1 ms | 10.5 MB |
| dagri_plan_targets_holds | fan | 100000 | 99999 | skipped | - | 3.85 s | 98.9 MB |
| dagri_plan_targets_holds | layered | 100 | 270 | 1.03 s | 19.3 MB | 11.8 ms | 233 kB |
| dagri_plan_targets_holds | layered | 1000 | 2904 | > 30 s | - | 94.5 ms | 2.1 MB |
| dagri_plan_targets_holds | layered | 10000 | 29700 | skipped | - | 1.01 s | 23.2 MB |
| dagri_plan_targets_holds | dense | 100 | 2175 | 6.24 s | - | 43.6 ms | 1.1 MB |
| dagri_plan_targets_holds | dense | 1000 | 24675 | skipped | - | 495.5 ms | 11.3 MB |
| dagri_plan_targets_holds | dense | 10000 | 249675 | skipped | - | 5.10 s | - |
| dagri_plan_targets_holds | parallel | 100 | 396 | 1.37 s | 18.0 MB | 11.8 ms | 250 kB |
| dagri_plan_targets_holds | parallel | 1000 | 3996 | 23.37 s | - | 108.7 ms | 2.3 MB |
| dagri_plan_targets_holds | parallel | 10000 | 39996 | skipped | - | 996.9 ms | 25.1 MB |
| dagri_order_edges | chain | 100 | 99 | 495 µs | 3 kB | 442 µs | 3 kB |
| dagri_order_edges | chain | 1000 | 999 | 7.5 ms | 28 kB | 6.5 ms | 28 kB |
| dagri_order_edges | chain | 10000 | 9999 | 110.4 ms | 280 kB | 87.6 ms | 280 kB |
| dagri_order_edges | chain | 100000 | 99999 | 953.1 ms | 2.8 MB | 1.34 s | 2.8 MB |
| dagri_order_edges | fan | 100 | 99 | 474 µs | 3 kB | 539 µs | 3 kB |
| dagri_order_edges | fan | 1000 | 999 | 7.2 ms | 28 kB | 6.4 ms | 28 kB |
| dagri_order_edges | fan | 10000 | 9999 | 97.9 ms | 280 kB | 111.3 ms | 280 kB |
| dagri_order_edges | fan | 100000 | 99999 | 1.08 s | 2.8 MB | 1.41 s | 2.8 MB |
| dagri_order_edges | layered | 100 | 270 | 3.1 ms | 8 kB | 1.5 ms | 8 kB |
| dagri_order_edges | layered | 1000 | 2904 | 18.7 ms | 82 kB | 29.3 ms | 82 kB |
| dagri_order_edges | layered | 10000 | 29700 | 266.8 ms | 832 kB | 279.1 ms | 832 kB |
| dagri_order_edges | dense | 100 | 2175 | 21.2 ms | 61 kB | 17.0 ms | 61 kB |
| dagri_order_edges | dense | 1000 | 24675 | 235.8 ms | 691 kB | 270.2 ms | 691 kB |
| dagri_order_edges | dense | 10000 | 249675 | 3.23 s | 7.0 MB | 3.64 s | 7.0 MB |
| dagri_order_edges | parallel | 100 | 396 | 3.7 ms | 11 kB | 2.5 ms | 11 kB |
| dagri_order_edges | parallel | 1000 | 3996 | 32.5 ms | 112 kB | 40.8 ms | 112 kB |
| dagri_order_edges | parallel | 10000 | 39996 | 310.6 ms | 1.1 MB | 660.1 ms | 1.1 MB |
| dagri_edge_ids | chain | 100 | 99 | 208 µs | 4 kB | 174 µs | 4 kB |
| dagri_edge_ids | chain | 1000 | 999 | 2.3 ms | 36 kB | 2.4 ms | 36 kB |
| dagri_edge_ids | chain | 10000 | 9999 | 42.3 ms | 411 kB | 38.0 ms | 411 kB |
| dagri_edge_ids | chain | 100000 | 99999 | 634.8 ms | 3.8 MB | 766.9 ms | 3.8 MB |
| dagri_edge_ids | fan | 100 | 99 | 180 µs | 4 kB | 179 µs | 4 kB |
| dagri_edge_ids | fan | 1000 | 999 | 2.3 ms | 36 kB | 2.8 ms | 36 kB |
| dagri_edge_ids | fan | 10000 | 9999 | 37.4 ms | 411 kB | 49.3 ms | 411 kB |
| dagri_edge_ids | fan | 100000 | 99999 | 664.5 ms | 3.8 MB | 853.7 ms | 3.8 MB |
| dagri_edge_ids | layered | 100 | 270 | 532 µs | 12 kB | 531 µs | 12 kB |
| dagri_edge_ids | layered | 1000 | 2904 | 10.0 ms | 114 kB | 11.5 ms | 114 kB |
| dagri_edge_ids | layered | 10000 | 29700 | 133.0 ms | 1.1 MB | 167.1 ms | 1.1 MB |
| dagri_edge_ids | dense | 100 | 2175 | 9.7 ms | 94 kB | 6.4 ms | 94 kB |
| dagri_edge_ids | dense | 1000 | 24675 | 215.2 ms | 953 kB | 126.4 ms | 953 kB |
| dagri_edge_ids | dense | 10000 | 249675 | 1.89 s | 9.1 MB | 2.22 s | 9.1 MB |
| dagri_edge_ids | parallel | 100 | 396 | 927 µs | 15 kB | 945 µs | 15 kB |
| dagri_edge_ids | parallel | 1000 | 3996 | 15.1 ms | 145 kB | 16.0 ms | 145 kB |
| dagri_edge_ids | parallel | 10000 | 39996 | 199.3 ms | 1.6 MB | 257.0 ms | 1.6 MB |
| dagri_graph_diff | chain | 100 | 99 | 50.8 ms | 934 kB | 4.5 ms | 112 kB |
| dagri_graph_diff | chain | 1000 | 999 | 627.0 ms | 75.4 MB | 27.2 ms | 1.0 MB |
| dagri_graph_diff | chain | 10000 | 9999 | > 30 s | - | 421.6 ms | 11.8 MB |
| dagri_graph_diff | chain | 100000 | 99999 | skipped | - | 5.50 s | - |
| dagri_graph_diff | fan | 100 | 99 | 52.9 ms | 934 kB | 5.6 ms | 112 kB |
| dagri_graph_diff | fan | 1000 | 999 | 409.7 ms | 75.4 MB | 30.2 ms | 1.0 MB |
| dagri_graph_diff | fan | 10000 | 9999 | > 30 s | - | 264.0 ms | 11.8 MB |
| dagri_graph_diff | fan | 100000 | 99999 | skipped | - | 5.14 s | - |
| dagri_graph_diff | layered | 100 | 270 | 295.7 ms | 2.6 MB | 7.1 ms | 245 kB |
| dagri_graph_diff | layered | 1000 | 2904 | 1.79 s | 227.7 MB | 76.4 ms | 2.4 MB |
| dagri_graph_diff | layered | 10000 | 29700 | > 30 s | - | 1.24 s | 23.4 MB |
| dagri_graph_diff | dense | 100 | 2175 | 727.1 ms | 27.3 MB | 48.4 ms | 1.6 MB |
| dagri_graph_diff | dense | 1000 | 24675 | 27.30 s | - | 748.5 ms | 16.5 MB |
| dagri_graph_diff | dense | 10000 | 249675 | skipped | - | 13.59 s | - |
| dagri_graph_diff | parallel | 100 | 396 | 569.7 ms | 3.8 MB | 9.4 ms | 311 kB |
| dagri_graph_diff | parallel | 1000 | 3996 | 2.34 s | 320.1 MB | 118.6 ms | 2.9 MB |
| dagri_graph_diff | parallel | 10000 | 39996 | > 30 s | - | 1.45 s | 32.2 MB |
| dagri_graph_diff_values | chain | 100 | 99 | 39.2 ms | 934 kB | 3.9 ms | 114 kB |
| dagri_graph_diff_values | chain | 1000 | 999 | 526.9 ms | 75.4 MB | 31.3 ms | 1.1 MB |
| dagri_graph_diff_values | chain | 10000 | 9999 | > 30 s | - | 326.0 ms | 11.9 MB |
| dagri_graph_diff_values | chain | 100000 | 99999 | skipped | - | 6.42 s | - |
| dagri_graph_diff_values | fan | 100 | 99 | 37.3 ms | 934 kB | 5.0 ms | 114 kB |
| dagri_graph_diff_values | fan | 1000 | 999 | 695.6 ms | 75.4 MB | 30.8 ms | 1.1 MB |
| dagri_graph_diff_values | fan | 10000 | 9999 | > 30 s | - | 325.4 ms | 11.9 MB |
| dagri_graph_diff_values | fan | 100000 | 99999 | skipped | - | 6.04 s | - |
| dagri_graph_diff_values | layered | 100 | 270 | 191.8 ms | 2.6 MB | 6.7 ms | 246 kB |
| dagri_graph_diff_values | layered | 1000 | 2904 | 1.69 s | 227.7 MB | 82.8 ms | 2.4 MB |
| dagri_graph_diff_values | layered | 10000 | 29700 | > 30 s | - | 1.00 s | 23.5 MB |
| dagri_graph_diff_values | dense | 100 | 2175 | 760.7 ms | 27.3 MB | 53.3 ms | 1.6 MB |
| dagri_graph_diff_values | dense | 1000 | 24675 | 24.72 s | - | 1.11 s | 16.5 MB |
| dagri_graph_diff_values | dense | 10000 | 249675 | skipped | - | 12.71 s | - |
| dagri_graph_diff_values | parallel | 100 | 396 | 255.9 ms | 3.8 MB | 9.4 ms | 313 kB |
| dagri_graph_diff_values | parallel | 1000 | 3996 | 3.76 s | 320.1 MB | 114.6 ms | 2.9 MB |
| dagri_graph_diff_values | parallel | 10000 | 39996 | > 30 s | - | 1.28 s | 32.3 MB |
| dagri_nodes_df | chain | 100 | 99 | 18.7 ms | 439 kB | 4.0 ms | 17 kB |
| dagri_nodes_df | chain | 1000 | 999 | 270.9 ms | 37.4 MB | 65.6 ms | 160 kB |
| dagri_nodes_df | chain | 10000 | 9999 | 16.14 s | - | 371.3 ms | 1.7 MB |
| dagri_nodes_df | chain | 100000 | 99999 | skipped | - | 5.10 s | - |
| dagri_nodes_df | fan | 100 | 99 | 16.4 ms | 439 kB | 4.7 ms | 17 kB |
| dagri_nodes_df | fan | 1000 | 999 | 336.4 ms | 37.4 MB | 42.2 ms | 160 kB |
| dagri_nodes_df | fan | 10000 | 9999 | 16.24 s | - | 437.5 ms | 1.7 MB |
| dagri_nodes_df | fan | 100000 | 99999 | skipped | - | 5.59 s | - |
| dagri_nodes_df | layered | 100 | 270 | 75.3 ms | 1.2 MB | 6.7 ms | 31 kB |
| dagri_nodes_df | layered | 1000 | 2904 | 740.7 ms | 113.2 MB | 53.1 ms | 304 kB |
| dagri_nodes_df | layered | 10000 | 29700 | > 30 s | - | 462.6 ms | 3.1 MB |
| dagri_nodes_df | dense | 100 | 2175 | 301.1 ms | 13.1 MB | 17.0 ms | 179 kB |
| dagri_nodes_df | dense | 1000 | 24675 | 7.39 s | - | 181.1 ms | 1.9 MB |
| dagri_nodes_df | dense | 10000 | 249675 | skipped | - | 2.08 s | 18.7 MB |
| dagri_nodes_df | parallel | 100 | 396 | 156.6 ms | 1.8 MB | 8.8 ms | 39 kB |
| dagri_nodes_df | parallel | 1000 | 3996 | 972.4 ms | 159.2 MB | 71.4 ms | 372 kB |
| dagri_nodes_df | parallel | 10000 | 39996 | > 30 s | - | 585.7 ms | 4.0 MB |
| dagri_edges_df | chain | 100 | 99 | 19.5 ms | 437 kB | 3.5 ms | 16 kB |
| dagri_edges_df | chain | 1000 | 999 | 254.8 ms | 37.4 MB | 33.1 ms | 144 kB |
| dagri_edges_df | chain | 10000 | 9999 | 15.70 s | - | 236.3 ms | 1.6 MB |
| dagri_edges_df | chain | 100000 | 99999 | skipped | - | 4.67 s | 15.0 MB |
| dagri_edges_df | fan | 100 | 99 | 21.8 ms | 437 kB | 3.4 ms | 16 kB |
| dagri_edges_df | fan | 1000 | 999 | 250.3 ms | 37.4 MB | 38.3 ms | 144 kB |
| dagri_edges_df | fan | 10000 | 9999 | 16.99 s | - | 283.3 ms | 1.6 MB |
| dagri_edges_df | fan | 100000 | 99999 | skipped | - | 4.33 s | 15.0 MB |
| dagri_edges_df | layered | 100 | 270 | 78.8 ms | 1.2 MB | 10.2 ms | 36 kB |
| dagri_edges_df | layered | 1000 | 2904 | 768.5 ms | 113.2 MB | 97.2 ms | 364 kB |
| dagri_edges_df | layered | 10000 | 29700 | > 30 s | - | 967.6 ms | 3.7 MB |
| dagri_edges_df | dense | 100 | 2175 | 339.3 ms | 13.2 MB | 70.4 ms | 260 kB |
| dagri_edges_df | dense | 1000 | 24675 | 6.73 s | - | 879.8 ms | 2.8 MB |
| dagri_edges_df | dense | 10000 | 249675 | skipped | - | 7.83 s | - |
| dagri_edges_df | parallel | 100 | 396 | 127.5 ms | 1.8 MB | 13.3 ms | 49 kB |
| dagri_edges_df | parallel | 1000 | 3996 | 1.08 s | 159.3 MB | 169.9 ms | 476 kB |
| dagri_edges_df | parallel | 10000 | 39996 | > 30 s | - | 1.41 s | 5.0 MB |
| dagri_gates_df | chain | 100 | 99 | 10.3 ms | 433 kB | 1.4 ms | 11 kB |
| dagri_gates_df | chain | 1000 | 999 | 198.7 ms | 37.4 MB | 7.5 ms | 107 kB |
| dagri_gates_df | chain | 10000 | 9999 | 17.46 s | - | 67.9 ms | 1.2 MB |
| dagri_gates_df | chain | 100000 | 99999 | skipped | - | 1.35 s | 11.3 MB |
| dagri_gates_df | fan | 100 | 99 | 12.8 ms | 433 kB | 1.6 ms | 11 kB |
| dagri_gates_df | fan | 1000 | 999 | 438.5 ms | 37.4 MB | 10.2 ms | 107 kB |
| dagri_gates_df | fan | 10000 | 9999 | 16.39 s | - | 72.6 ms | 1.2 MB |
| dagri_gates_df | fan | 100000 | 99999 | skipped | - | 974.8 ms | 11.3 MB |
| dagri_gates_df | layered | 100 | 270 | 47.6 ms | 1.2 MB | 2.3 ms | 26 kB |
| dagri_gates_df | layered | 1000 | 2904 | 656.3 ms | 113.1 MB | 22.6 ms | 257 kB |
| dagri_gates_df | layered | 10000 | 29700 | > 30 s | - | 249.9 ms | 2.6 MB |
| dagri_gates_df | dense | 100 | 2175 | 188.6 ms | 13.1 MB | 17.9 ms | 180 kB |
| dagri_gates_df | dense | 1000 | 24675 | 7.12 s | - | 195.4 ms | 1.9 MB |
| dagri_gates_df | dense | 10000 | 249675 | skipped | - | 1.71 s | 18.9 MB |
| dagri_gates_df | parallel | 100 | 396 | 95.8 ms | 1.8 MB | 5.1 ms | 35 kB |
| dagri_gates_df | parallel | 1000 | 3996 | 819.0 ms | 159.2 MB | 40.1 ms | 328 kB |
| dagri_gates_df | parallel | 10000 | 39996 | > 30 s | - | 346.2 ms | 3.6 MB |
| dagri_mermaid | chain | 100 | 99 | 45.3 ms | 809 kB | 6.0 ms | 51 kB |
| dagri_mermaid | chain | 1000 | 999 | 515.1 ms | 73.7 MB | 68.6 ms | 471 kB |
| dagri_mermaid | chain | 10000 | 9999 | > 30 s | - | 561.5 ms | 6.2 MB |
| dagri_mermaid | chain | 100000 | 99999 | skipped | - | 12.54 s | - |
| dagri_mermaid | fan | 100 | 99 | 53.0 ms | 809 kB | 6.4 ms | 51 kB |
| dagri_mermaid | fan | 1000 | 999 | 942.5 ms | 73.6 MB | 60.0 ms | 471 kB |
| dagri_mermaid | fan | 10000 | 9999 | > 30 s | - | 646.0 ms | 5.1 MB |
| dagri_mermaid | fan | 100000 | 99999 | skipped | - | 10.90 s | - |
| dagri_mermaid | layered | 100 | 270 | 96.5 ms | 2.1 MB | 10.1 ms | 107 kB |
| dagri_mermaid | layered | 1000 | 2904 | 1.72 s | 209.8 MB | 132.8 ms | 1.0 MB |
| dagri_mermaid | layered | 10000 | 29700 | > 30 s | - | 1.92 s | 10.3 MB |
| dagri_mermaid | dense | 100 | 2175 | 618.2 ms | 35.9 MB | 57.1 ms | 703 kB |
| dagri_mermaid | dense | 1000 | 24675 | > 30 s | - | 882.9 ms | 7.2 MB |
| dagri_mermaid | dense | 10000 | 249675 | skipped | - | 11.38 s | - |
| dagri_mermaid | parallel | 100 | 396 | 148.1 ms | 3.3 MB | 14.7 ms | 136 kB |
| dagri_mermaid | parallel | 1000 | 3996 | 1.72 s | 303.6 MB | 164.4 ms | 1.3 MB |
| dagri_mermaid | parallel | 10000 | 39996 | > 30 s | - | 2.24 s | 14.1 MB |
| print_graph | chain | 100 | 99 | 983 µs | 2 kB | 917 µs | 2 kB |
| print_graph | chain | 1000 | 999 | 1.1 ms | 2 kB | 944 µs | 2 kB |
| print_graph | chain | 10000 | 9999 | 1.4 ms | 2 kB | 944 µs | 2 kB |
| print_graph | chain | 100000 | 99999 | 1.0 ms | 2 kB | 1.5 ms | 2 kB |
| print_graph | fan | 100 | 99 | 3.3 ms | 2 kB | 894 µs | 2 kB |
| print_graph | fan | 1000 | 999 | 1.3 ms | 2 kB | 1.5 ms | 2 kB |
| print_graph | fan | 10000 | 9999 | 1.1 ms | 2 kB | 1.3 ms | 2 kB |
| print_graph | fan | 100000 | 99999 | 992 µs | 2 kB | 2.1 ms | 2 kB |
| print_graph | layered | 100 | 270 | 4.3 ms | 2 kB | 1.5 ms | 2 kB |
| print_graph | layered | 1000 | 2904 | 1.3 ms | 2 kB | 1.1 ms | 2 kB |
| print_graph | layered | 10000 | 29700 | 919 µs | 2 kB | 1.1 ms | 2 kB |
| print_graph | dense | 100 | 2175 | 1.1 ms | 2 kB | 1.6 ms | 2 kB |
| print_graph | dense | 1000 | 24675 | 2.2 ms | 2 kB | 1.0 ms | 2 kB |
| print_graph | dense | 10000 | 249675 | 1.2 ms | 2 kB | 2.8 ms | 2 kB |
| print_graph | parallel | 100 | 396 | 1.3 ms | 2 kB | 1.2 ms | 2 kB |
| print_graph | parallel | 1000 | 3996 | 1.4 ms | 2 kB | 828 µs | 2 kB |
| print_graph | parallel | 10000 | 39996 | 2.9 ms | 2 kB | 1.3 ms | 2 kB |
| print_plan | chain | 100 | 99 | 302 µs | 0 B | 283 µs | 0 B |
| print_plan | chain | 1000 | 999 | 271 µs | 0 B | 334 µs | 0 B |
| print_plan | chain | 10000 | 9999 | 339 µs | 0 B | 288 µs | 0 B |
| print_plan | chain | 100000 | 99999 | 251 µs | 0 B | 301 µs | 0 B |
| print_plan | fan | 100 | 99 | 275 µs | 0 B | 275 µs | 0 B |
| print_plan | fan | 1000 | 999 | 239 µs | 0 B | 282 µs | 0 B |
| print_plan | fan | 10000 | 9999 | 270 µs | 0 B | 514 µs | 0 B |
| print_plan | fan | 100000 | 99999 | 268 µs | 0 B | 448 µs | 0 B |
| print_plan | layered | 100 | 270 | 280 µs | 0 B | 313 µs | 0 B |
| print_plan | layered | 1000 | 2904 | 312 µs | 0 B | 281 µs | 0 B |
| print_plan | layered | 10000 | 29700 | 266 µs | 0 B | 506 µs | 0 B |
| print_plan | dense | 100 | 2175 | 311 µs | 0 B | 322 µs | 0 B |
| print_plan | dense | 1000 | 24675 | 290 µs | 0 B | 256 µs | 0 B |
| print_plan | dense | 10000 | 249675 | 366 µs | 0 B | 263 µs | 0 B |
| print_plan | parallel | 100 | 396 | 451 µs | 0 B | 277 µs | 0 B |
| print_plan | parallel | 1000 | 3996 | 288 µs | 0 B | 352 µs | 0 B |
| print_plan | parallel | 10000 | 39996 | 255 µs | 0 B | 354 µs | 0 B |
| dagri_add_node | chain | 100 | 99 | 13.3 ms | 436 kB | 1.0 ms | 15 kB |
| dagri_add_node | chain | 1000 | 999 | 181.6 ms | 37.4 MB | 6.6 ms | 137 kB |
| dagri_add_node | chain | 10000 | 9999 | 14.20 s | - | 56.7 ms | 1.5 MB |
| dagri_add_node | chain | 100000 | 99999 | skipped | - | 1.36 s | 14.3 MB |
| dagri_add_node | fan | 100 | 99 | 13.9 ms | 436 kB | 610 µs | 15 kB |
| dagri_add_node | fan | 1000 | 999 | 338.1 ms | 37.4 MB | 4.6 ms | 137 kB |
| dagri_add_node | fan | 10000 | 9999 | 15.22 s | - | 82.4 ms | 1.5 MB |
| dagri_add_node | fan | 100000 | 99999 | skipped | - | 910.7 ms | 14.3 MB |
| dagri_add_node | layered | 100 | 270 | 106.7 ms | 1.2 MB | 1.3 ms | 29 kB |
| dagri_add_node | layered | 1000 | 2904 | 692.8 ms | 113.2 MB | 17.4 ms | 280 kB |
| dagri_add_node | layered | 10000 | 29700 | > 30 s | - | 229.3 ms | 2.9 MB |
| dagri_add_node | dense | 100 | 2175 | 280.1 ms | 13.1 MB | 11.4 ms | 177 kB |
| dagri_add_node | dense | 1000 | 24675 | 6.78 s | - | 125.0 ms | 1.9 MB |
| dagri_add_node | dense | 10000 | 249675 | skipped | - | 1.78 s | 18.4 MB |
| dagri_add_node | parallel | 100 | 396 | 112.8 ms | 1.8 MB | 2.0 ms | 37 kB |
| dagri_add_node | parallel | 1000 | 3996 | 869.2 ms | 159.2 MB | 25.5 ms | 348 kB |
| dagri_add_node | parallel | 10000 | 39996 | > 30 s | - | 318.8 ms | 3.8 MB |
| dagri_update_node | chain | 100 | 99 | 10.3 ms | 435 kB | 655 µs | 13 kB |
| dagri_update_node | chain | 1000 | 999 | 246.0 ms | 37.4 MB | 5.4 ms | 120 kB |
| dagri_update_node | chain | 10000 | 9999 | 20.36 s | - | 70.2 ms | 1.3 MB |
| dagri_update_node | chain | 100000 | 99999 | skipped | - | 1.26 s | 12.6 MB |
| dagri_update_node | fan | 100 | 99 | 9.7 ms | 435 kB | 589 µs | 13 kB |
| dagri_update_node | fan | 1000 | 999 | 201.1 ms | 37.4 MB | 4.3 ms | 120 kB |
| dagri_update_node | fan | 10000 | 9999 | 14.21 s | - | 74.7 ms | 1.3 MB |
| dagri_update_node | fan | 100000 | 99999 | skipped | - | 633.4 ms | 12.6 MB |
| dagri_update_node | layered | 100 | 270 | 67.3 ms | 1.2 MB | 1.4 ms | 27 kB |
| dagri_update_node | layered | 1000 | 2904 | 661.4 ms | 113.1 MB | 18.9 ms | 263 kB |
| dagri_update_node | layered | 10000 | 29700 | > 30 s | - | 220.5 ms | 2.7 MB |
| dagri_update_node | dense | 100 | 2175 | 246.2 ms | 13.1 MB | 17.1 ms | 175 kB |
| dagri_update_node | dense | 1000 | 24675 | 5.88 s | - | 138.6 ms | 1.9 MB |
| dagri_update_node | dense | 10000 | 249675 | skipped | - | 1.71 s | 18.3 MB |
| dagri_update_node | parallel | 100 | 396 | 97.2 ms | 1.8 MB | 1.7 ms | 35 kB |
| dagri_update_node | parallel | 1000 | 3996 | 1.30 s | 159.2 MB | 22.0 ms | 332 kB |
| dagri_update_node | parallel | 10000 | 39996 | > 30 s | - | 371.0 ms | 3.6 MB |
| dagri_remove_node | chain | 100 | 99 | 24.4 ms | 443 kB | 1.1 ms | 22 kB |
| dagri_remove_node | chain | 1000 | 999 | 250.4 ms | 37.5 MB | 13.6 ms | 204 kB |
| dagri_remove_node | chain | 10000 | 9999 | 13.76 s | - | 126.5 ms | 2.4 MB |
| dagri_remove_node | chain | 100000 | 99999 | skipped | - | 1.44 s | 22.8 MB |
| dagri_remove_node | fan | 100 | 99 | 17.7 ms | 443 kB | 1.2 ms | 22 kB |
| dagri_remove_node | fan | 1000 | 999 | 274.0 ms | 37.5 MB | 13.0 ms | 204 kB |
| dagri_remove_node | fan | 10000 | 9999 | 16.47 s | - | 174.5 ms | 2.3 MB |
| dagri_remove_node | fan | 100000 | 99999 | skipped | - | 3.03 s | 21.7 MB |
| dagri_remove_node | layered | 100 | 270 | 43.1 ms | 1.2 MB | 2.8 ms | 47 kB |
| dagri_remove_node | layered | 1000 | 2904 | 785.9 ms | 113.4 MB | 45.4 ms | 541 kB |
| dagri_remove_node | layered | 10000 | 29700 | > 30 s | - | 460.8 ms | 5.5 MB |
| dagri_remove_node | dense | 100 | 2175 | 260.2 ms | 13.4 MB | 41.7 ms | 458 kB |
| dagri_remove_node | dense | 1000 | 24675 | 7.86 s | - | 289.5 ms | 5.0 MB |
| dagri_remove_node | dense | 10000 | 249675 | skipped | - | 3.80 s | 50.3 MB |
| dagri_remove_node | parallel | 100 | 396 | 63.4 ms | 1.9 MB | 5.8 ms | 64 kB |
| dagri_remove_node | parallel | 1000 | 3996 | 1.47 s | 159.5 MB | 58.5 ms | 683 kB |
| dagri_remove_node | parallel | 10000 | 39996 | > 30 s | - | 636.7 ms | 7.3 MB |
| dagri_add_edge | chain | 100 | 99 | 63.9 ms | 1.3 MB | 1.4 ms | 49 kB |
| dagri_add_edge | chain | 1000 | 999 | 699.2 ms | 112.3 MB | 18.9 ms | 454 kB |
| dagri_add_edge | chain | 10000 | 9999 | > 30 s | - | 152.2 ms | 4.9 MB |
| dagri_add_edge | chain | 100000 | 99999 | skipped | - | 1.91 s | 46.8 MB |
| dagri_add_edge | fan | 100 | 99 | 47.3 ms | 1.5 MB | 1.4 ms | 49 kB |
| dagri_add_edge | fan | 1000 | 999 | 753.2 ms | 131.9 MB | 15.7 ms | 454 kB |
| dagri_add_edge | fan | 10000 | 9999 | > 30 s | - | 133.4 ms | 4.9 MB |
| dagri_add_edge | fan | 100000 | 99999 | skipped | - | 1.59 s | 46.8 MB |
| dagri_add_edge | layered | 100 | 270 | 257.4 ms | 3.7 MB | 2.9 ms | 108 kB |
| dagri_add_edge | layered | 1000 | 2904 | 2.76 s | 339.6 MB | 33.8 ms | 1.1 MB |
| dagri_add_edge | layered | 10000 | 29700 | > 30 s | - | 361.5 ms | 10.7 MB |
| dagri_add_edge | dense | 100 | 2175 | 839.2 ms | 41.6 MB | 45.5 ms | 735 kB |
| dagri_add_edge | dense | 1000 | 24675 | 29.30 s | - | 273.4 ms | 7.8 MB |
| dagri_add_edge | dense | 10000 | 249675 | skipped | - | 3.81 s | 77.1 MB |
| dagri_add_edge | parallel | 100 | 396 | 515.7 ms | 5.5 MB | 4.4 ms | 132 kB |
| dagri_add_edge | parallel | 1000 | 3996 | 3.10 s | 477.7 MB | 60.6 ms | 1.2 MB |
| dagri_add_edge | parallel | 10000 | 39996 | > 30 s | - | 576.7 ms | 13.4 MB |
| dagri_update_edge | chain | 100 | 99 | 17.0 ms | 435 kB | 689 µs | 13 kB |
| dagri_update_edge | chain | 1000 | 999 | 206.0 ms | 37.4 MB | 6.0 ms | 120 kB |
| dagri_update_edge | chain | 10000 | 9999 | 16.43 s | - | 45.5 ms | 1.3 MB |
| dagri_update_edge | chain | 100000 | 99999 | skipped | - | 840.5 ms | 12.6 MB |
| dagri_update_edge | fan | 100 | 99 | 14.8 ms | 435 kB | 686 µs | 13 kB |
| dagri_update_edge | fan | 1000 | 999 | 266.3 ms | 37.4 MB | 4.8 ms | 120 kB |
| dagri_update_edge | fan | 10000 | 9999 | 16.09 s | - | 49.8 ms | 1.3 MB |
| dagri_update_edge | fan | 100000 | 99999 | skipped | - | 743.4 ms | 12.6 MB |
| dagri_update_edge | layered | 100 | 270 | 62.6 ms | 1.2 MB | 1.3 ms | 30 kB |
| dagri_update_edge | layered | 1000 | 2904 | 661.2 ms | 113.2 MB | 15.8 ms | 294 kB |
| dagri_update_edge | layered | 10000 | 29700 | > 30 s | - | 234.9 ms | 3.0 MB |
| dagri_update_edge | dense | 100 | 2175 | 267.5 ms | 13.2 MB | 12.8 ms | 208 kB |
| dagri_update_edge | dense | 1000 | 24675 | 6.03 s | - | 142.3 ms | 2.2 MB |
| dagri_update_edge | dense | 10000 | 249675 | skipped | - | 1.33 s | 22.1 MB |
| dagri_update_edge | parallel | 100 | 396 | 117.9 ms | 1.8 MB | 2.1 ms | 40 kB |
| dagri_update_edge | parallel | 1000 | 3996 | 870.7 ms | 159.2 MB | 27.0 ms | 379 kB |
| dagri_remove_edge | chain | 100 | 99 | 16.4 ms | 436 kB | 864 µs | 15 kB |
| dagri_remove_edge | chain | 1000 | 999 | 193.1 ms | 37.4 MB | 7.5 ms | 140 kB |
| dagri_remove_edge | chain | 10000 | 9999 | 16.71 s | - | 64.0 ms | 1.5 MB |
| dagri_remove_edge | chain | 100000 | 99999 | skipped | - | 739.8 ms | 14.5 MB |
| dagri_remove_edge | fan | 100 | 99 | 8.0 ms | 436 kB | 734 µs | 15 kB |
| dagri_remove_edge | fan | 1000 | 999 | 253.0 ms | 37.4 MB | 9.4 ms | 140 kB |
| dagri_remove_edge | fan | 10000 | 9999 | 20.61 s | - | 57.7 ms | 1.5 MB |
| dagri_remove_edge | fan | 100000 | 99999 | skipped | - | 781.5 ms | 14.5 MB |
| dagri_remove_edge | layered | 100 | 270 | 88.7 ms | 1.2 MB | 1.2 ms | 35 kB |
| dagri_remove_edge | layered | 1000 | 2904 | 979.0 ms | 113.2 MB | 23.7 ms | 351 kB |
| dagri_remove_edge | layered | 10000 | 29700 | > 30 s | - | 248.9 ms | 3.6 MB |
| dagri_remove_edge | dense | 100 | 2175 | 245.1 ms | 13.2 MB | 15.1 ms | 251 kB |
| dagri_remove_edge | dense | 1000 | 24675 | 7.04 s | - | 163.7 ms | 2.7 MB |
| dagri_remove_edge | dense | 10000 | 249675 | skipped | - | 1.58 s | 27.0 MB |
| dagri_remove_edge | parallel | 100 | 396 | 82.3 ms | 1.8 MB | 2.2 ms | 48 kB |
| dagri_remove_edge | parallel | 1000 | 3996 | 964.6 ms | 159.3 MB | 28.1 ms | 458 kB |
| dagri_add_gate | chain | 100 | 99 | 19.6 ms | 434 kB | 713 µs | 12 kB |
| dagri_add_gate | chain | 1000 | 999 | 160.5 ms | 37.4 MB | 4.5 ms | 115 kB |
| dagri_add_gate | chain | 10000 | 9999 | 16.38 s | - | 61.0 ms | 1.3 MB |
| dagri_add_gate | chain | 100000 | 99999 | skipped | - | 531.2 ms | 12.1 MB |
| dagri_add_gate | fan | 100 | 99 | 18.9 ms | 434 kB | 745 µs | 12 kB |
| dagri_add_gate | fan | 1000 | 999 | 192.6 ms | 37.4 MB | 8.8 ms | 115 kB |
| dagri_add_gate | fan | 10000 | 9999 | 18.46 s | - | 55.8 ms | 1.3 MB |
| dagri_add_gate | fan | 100000 | 99999 | skipped | - | 933.1 ms | 12.1 MB |
| dagri_add_gate | layered | 100 | 270 | 92.9 ms | 1.2 MB | 2.5 ms | 28 kB |
| dagri_add_gate | layered | 1000 | 2904 | 1.00 s | 113.2 MB | 15.5 ms | 280 kB |
| dagri_add_gate | layered | 10000 | 29700 | > 30 s | - | 181.0 ms | 2.9 MB |
| dagri_add_gate | dense | 100 | 2175 | 208.1 ms | 13.2 MB | 11.1 ms | 198 kB |
| dagri_add_gate | dense | 1000 | 24675 | 7.15 s | - | 155.7 ms | 2.1 MB |
| dagri_add_gate | dense | 10000 | 249675 | skipped | - | 1.48 s | 20.9 MB |
| dagri_add_gate | parallel | 100 | 396 | 77.8 ms | 1.8 MB | 1.9 ms | 38 kB |
| dagri_add_gate | parallel | 1000 | 3996 | 809.4 ms | 159.2 MB | 23.1 ms | 361 kB |
| dagri_update_gate | chain | 100 | 99 | 24.3 ms | 433 kB | 804 µs | 11 kB |
| dagri_update_gate | chain | 1000 | 999 | 222.0 ms | 37.4 MB | 5.8 ms | 106 kB |
| dagri_update_gate | chain | 10000 | 9999 | 19.72 s | - | 51.2 ms | 1.2 MB |
| dagri_update_gate | chain | 100000 | 99999 | skipped | - | 601.9 ms | 11.1 MB |
| dagri_update_gate | fan | 100 | 99 | 7.5 ms | 433 kB | 629 µs | 11 kB |
| dagri_update_gate | fan | 1000 | 999 | 247.6 ms | 37.4 MB | 5.6 ms | 106 kB |
| dagri_update_gate | fan | 10000 | 9999 | 15.23 s | - | 49.6 ms | 1.2 MB |
| dagri_update_gate | fan | 100000 | 99999 | skipped | - | 650.5 ms | 11.1 MB |
| dagri_update_gate | layered | 100 | 270 | 37.7 ms | 1.2 MB | 1.7 ms | 26 kB |
| dagri_update_gate | layered | 1000 | 2904 | 838.8 ms | 113.1 MB | 16.4 ms | 252 kB |
| dagri_update_gate | layered | 10000 | 29700 | > 30 s | - | 182.1 ms | 2.6 MB |
| dagri_update_gate | dense | 100 | 2175 | 256.1 ms | 13.1 MB | 11.4 ms | 177 kB |
| dagri_update_gate | dense | 1000 | 24675 | 6.53 s | - | 136.8 ms | 1.9 MB |
| dagri_update_gate | dense | 10000 | 249675 | skipped | - | 1.36 s | 18.5 MB |
| dagri_update_gate | parallel | 100 | 396 | 42.0 ms | 1.8 MB | 1.6 ms | 34 kB |
| dagri_update_gate | parallel | 1000 | 3996 | 776.0 ms | 159.2 MB | 21.9 ms | 322 kB |
| dagri_resolve_gate | chain | 100 | 99 | 37.1 ms | 433 kB | 550 µs | 11 kB |
| dagri_resolve_gate | chain | 1000 | 999 | 177.1 ms | 37.4 MB | 9.0 ms | 106 kB |
| dagri_resolve_gate | chain | 10000 | 9999 | 16.27 s | - | 64.1 ms | 1.2 MB |
| dagri_resolve_gate | chain | 100000 | 99999 | skipped | - | 700.9 ms | 11.1 MB |
| dagri_resolve_gate | fan | 100 | 99 | 8.7 ms | 433 kB | 576 µs | 11 kB |
| dagri_resolve_gate | fan | 1000 | 999 | 224.2 ms | 37.4 MB | 5.4 ms | 106 kB |
| dagri_resolve_gate | fan | 10000 | 9999 | 14.13 s | - | 43.9 ms | 1.2 MB |
| dagri_resolve_gate | fan | 100000 | 99999 | skipped | - | 642.3 ms | 11.1 MB |
| dagri_resolve_gate | layered | 100 | 270 | 78.9 ms | 1.2 MB | 1.4 ms | 26 kB |
| dagri_resolve_gate | layered | 1000 | 2904 | 1.06 s | 113.1 MB | 14.7 ms | 252 kB |
| dagri_resolve_gate | layered | 10000 | 29700 | > 30 s | - | 155.0 ms | 2.6 MB |
| dagri_resolve_gate | dense | 100 | 2175 | 514.9 ms | 13.1 MB | 12.0 ms | 177 kB |
| dagri_resolve_gate | dense | 1000 | 24675 | 6.40 s | - | 127.1 ms | 1.9 MB |
| dagri_resolve_gate | dense | 10000 | 249675 | skipped | - | 1.44 s | 18.5 MB |
| dagri_resolve_gate | parallel | 100 | 396 | 60.4 ms | 1.8 MB | 1.6 ms | 34 kB |
| dagri_resolve_gate | parallel | 1000 | 3996 | 776.2 ms | 159.2 MB | 23.9 ms | 322 kB |
| dagri_reopen_gate | chain | 100 | 99 | 40.2 ms | 433 kB | 555 µs | 11 kB |
| dagri_reopen_gate | chain | 1000 | 999 | 199.8 ms | 37.4 MB | 6.5 ms | 106 kB |
| dagri_reopen_gate | chain | 10000 | 9999 | 16.06 s | - | 77.1 ms | 1.2 MB |
| dagri_reopen_gate | chain | 100000 | 99999 | skipped | - | 631.4 ms | 11.1 MB |
| dagri_reopen_gate | fan | 100 | 99 | 20.0 ms | 433 kB | 548 µs | 11 kB |
| dagri_reopen_gate | fan | 1000 | 999 | 203.0 ms | 37.4 MB | 11.0 ms | 106 kB |
| dagri_reopen_gate | fan | 10000 | 9999 | 16.10 s | - | 47.6 ms | 1.2 MB |
| dagri_reopen_gate | fan | 100000 | 99999 | skipped | - | 820.1 ms | 11.1 MB |
| dagri_reopen_gate | layered | 100 | 270 | 36.7 ms | 1.2 MB | 1.9 ms | 26 kB |
| dagri_reopen_gate | layered | 1000 | 2904 | 1.19 s | 113.1 MB | 17.5 ms | 252 kB |
| dagri_reopen_gate | layered | 10000 | 29700 | > 30 s | - | 192.9 ms | 2.6 MB |
| dagri_reopen_gate | dense | 100 | 2175 | 397.0 ms | 13.1 MB | 17.0 ms | 177 kB |
| dagri_reopen_gate | dense | 1000 | 24675 | 5.66 s | - | 122.8 ms | 1.9 MB |
| dagri_reopen_gate | dense | 10000 | 249675 | skipped | - | 2.36 s | 18.5 MB |
| dagri_reopen_gate | parallel | 100 | 396 | 64.0 ms | 1.8 MB | 3.1 ms | 34 kB |
| dagri_reopen_gate | parallel | 1000 | 3996 | 1.81 s | 159.2 MB | 29.7 ms | 322 kB |
| dagri_remove_gate | chain | 100 | 99 | 23.6 ms | 433 kB | 732 µs | 11 kB |
| dagri_remove_gate | chain | 1000 | 999 | 213.2 ms | 37.4 MB | 4.7 ms | 107 kB |
| dagri_remove_gate | chain | 10000 | 9999 | 13.05 s | - | 42.6 ms | 1.2 MB |
| dagri_remove_gate | chain | 100000 | 99999 | skipped | - | 578.6 ms | 11.3 MB |
| dagri_remove_gate | fan | 100 | 99 | 11.9 ms | 433 kB | 623 µs | 11 kB |
| dagri_remove_gate | fan | 1000 | 999 | 203.3 ms | 37.4 MB | 7.7 ms | 107 kB |
| dagri_remove_gate | fan | 10000 | 9999 | 16.04 s | - | 67.2 ms | 1.2 MB |
| dagri_remove_gate | fan | 100000 | 99999 | skipped | - | 734.1 ms | 11.3 MB |
| dagri_remove_gate | layered | 100 | 270 | 71.0 ms | 1.2 MB | 1.2 ms | 26 kB |
| dagri_remove_gate | layered | 1000 | 2904 | 703.1 ms | 113.1 MB | 15.6 ms | 257 kB |
| dagri_remove_gate | layered | 10000 | 29700 | > 30 s | - | 179.4 ms | 2.6 MB |
| dagri_remove_gate | dense | 100 | 2175 | 388.5 ms | 13.1 MB | 12.8 ms | 180 kB |
| dagri_remove_gate | dense | 1000 | 24675 | 6.19 s | - | 131.2 ms | 1.9 MB |
| dagri_remove_gate | dense | 10000 | 249675 | skipped | - | 1.80 s | 18.9 MB |
| dagri_remove_gate | parallel | 100 | 396 | 40.5 ms | 1.8 MB | 2.0 ms | 35 kB |
| dagri_remove_gate | parallel | 1000 | 3996 | 924.7 ms | 159.2 MB | 25.5 ms | 328 kB |
| build_by_edits | chain | 100 | 99 | 1.86 s | 63.5 MB | 203.0 ms | 3.2 MB |
| build_by_edits | chain | 300 | 299 | 18.74 s | - | 808.0 ms | 29.6 MB |
| build_by_edits | chain | 1000 | 999 | 289.78 s | - | 11.23 s | - |

Growth exponent of time (and of allocated memory) in V between the two largest finished sizes

| operation | shape | time before | mem before | time after | mem after |
|---|---|---:|---:|---:|---:|
| validate_graph | chain | 1.15 | 1.94 | 0.98 | 0.97 |
| validate_graph | fan | 1.80 | 1.94 | 1.08 | 0.97 |
| validate_graph | layered | 1.60 | 1.97 | 1.21 | 1.02 |
| validate_graph | dense | 1.50 | - | 1.01 | 0.99 |
| validate_graph | parallel | 1.50 | 1.94 | 1.00 | 0.98 |
| dagri_node | chain | 1.82 | 1.94 | 0.90 | 0.97 |
| dagri_node | fan | 1.59 | 1.94 | 1.19 | 0.97 |
| dagri_node | layered | 1.35 | 1.97 | 0.99 | 1.02 |
| dagri_node | dense | 1.37 | - | 1.07 | 0.99 |
| dagri_node | parallel | 1.36 | 1.94 | 1.01 | 0.98 |
| dagri_edge | chain | 1.49 | 1.94 | 1.37 | 0.97 |
| dagri_edge | fan | 1.85 | 1.94 | 1.06 | 0.97 |
| dagri_edge | layered | 1.27 | 1.97 | 1.08 | 1.02 |
| dagri_edge | dense | 1.29 | - | 1.37 | 1.00 |
| dagri_edge | parallel | 1.62 | 1.94 | 0.95 | 0.98 |
| dagri_gate | chain | 1.41 | 1.94 | 1.37 | 0.97 |
| dagri_gate | fan | 1.81 | 1.94 | 1.07 | 0.97 |
| dagri_gate | layered | 1.83 | 1.97 | 1.10 | 1.02 |
| dagri_gate | dense | 1.38 | - | 1.09 | 0.99 |
| dagri_gate | parallel | 1.63 | 1.94 | 1.08 | 0.98 |
| dagri_nodes | chain | 1.43 | 1.94 | 1.15 | 0.97 |
| dagri_nodes | fan | 1.70 | 1.94 | 1.10 | 0.97 |
| dagri_nodes | layered | 1.31 | 1.97 | 1.00 | 1.02 |
| dagri_nodes | dense | 1.31 | - | 0.99 | 0.99 |
| dagri_nodes | parallel | 1.54 | 1.94 | 1.09 | 0.98 |
| dagri_edges | chain | 1.51 | 1.94 | 1.17 | 0.97 |
| dagri_edges | fan | 1.59 | 1.94 | 1.03 | 0.97 |
| dagri_edges | layered | 1.67 | 1.97 | 1.01 | 1.02 |
| dagri_edges | dense | 1.46 | - | 0.87 | 0.99 |
| dagri_edges | parallel | 1.56 | 1.94 | 0.98 | 0.98 |
| dagri_gates | chain | 1.55 | 1.94 | 1.08 | 0.97 |
| dagri_gates | fan | 1.41 | 1.94 | 0.99 | 0.97 |
| dagri_gates | layered | 1.65 | 1.97 | 1.08 | 1.02 |
| dagri_gates | dense | 1.47 | - | 0.98 | 0.99 |
| dagri_gates | parallel | 1.54 | 1.94 | 1.04 | 0.98 |
| dagri_upstream | chain | 1.64 | 1.93 | 0.86 | 0.98 |
| dagri_upstream | fan | 1.43 | 1.93 | 1.05 | 0.98 |
| dagri_upstream | layered | 1.30 | 1.96 | 0.98 | 1.01 |
| dagri_upstream | dense | 1.40 | - | 1.02 | 1.00 |
| dagri_upstream | parallel | 1.35 | 1.94 | 1.23 | 1.03 |
| dagri_downstream | chain | 1.62 | 1.93 | 0.94 | 0.98 |
| dagri_downstream | fan | 1.40 | 1.93 | 1.28 | 0.98 |
| dagri_downstream | layered | 1.64 | 1.96 | 0.95 | 1.01 |
| dagri_downstream | dense | 1.45 | - | 1.04 | 1.00 |
| dagri_downstream | parallel | 1.26 | 1.94 | 1.12 | 0.99 |
| dagri_incoming_edges | chain | 1.60 | 1.93 | 1.04 | 0.98 |
| dagri_incoming_edges | fan | 1.58 | 1.93 | 1.03 | 0.98 |
| dagri_incoming_edges | layered | 1.48 | 1.96 | 1.41 | 1.01 |
| dagri_incoming_edges | dense | 1.31 | - | 1.12 | 1.00 |
| dagri_incoming_edges | parallel | 1.40 | 1.94 | 1.16 | 0.99 |
| dagri_outgoing_edges | chain | 1.67 | 1.93 | 1.08 | 0.98 |
| dagri_outgoing_edges | fan | 1.91 | 1.93 | 1.02 | 0.98 |
| dagri_outgoing_edges | layered | 1.70 | 1.96 | 1.24 | 1.01 |
| dagri_outgoing_edges | dense | 1.39 | - | 1.11 | 1.00 |
| dagri_outgoing_edges | parallel | 1.49 | 1.94 | 1.18 | 0.99 |
| dagri_ancestors | chain | 1.49 | 1.94 | 1.17 | 0.98 |
| dagri_ancestors | fan | 1.89 | 1.94 | 1.04 | 0.98 |
| dagri_ancestors | layered | 1.80 | - | 1.18 | 1.02 |
| dagri_ancestors | dense | 1.62 | - | 1.07 | 0.99 |
| dagri_ancestors | parallel | 1.42 | 1.94 | 1.09 | 1.04 |
| dagri_descendants | chain | 1.64 | 1.94 | 1.07 | 0.98 |
| dagri_descendants | fan | 1.76 | 1.95 | 1.04 | 0.98 |
| dagri_descendants | layered | 1.82 | - | 1.17 | 1.02 |
| dagri_descendants | dense | - | - | 1.17 | 1.02 |
| dagri_descendants | parallel | 1.43 | 1.94 | 1.08 | 1.04 |
| dagri_has_path | chain | 1.24 | 1.94 | 1.18 | 0.98 |
| dagri_has_path | fan | 1.67 | 1.95 | 1.03 | 0.98 |
| dagri_has_path | layered | 1.55 | 2.00 | 1.19 | 1.02 |
| dagri_has_path | dense | - | - | 1.10 | 0.99 |
| dagri_has_path | parallel | 1.33 | 1.94 | 1.04 | 1.03 |
| dagri_roots | chain | 2.01 | 1.93 | 1.07 | 0.97 |
| dagri_roots | fan | 1.83 | 1.93 | 1.14 | 0.97 |
| dagri_roots | layered | 1.37 | 1.96 | 1.05 | 1.02 |
| dagri_roots | dense | 1.05 | - | 1.08 | 0.99 |
| dagri_roots | parallel | 1.17 | 1.94 | 1.05 | 0.97 |
| dagri_leaves | chain | 1.85 | 1.93 | 1.13 | 0.97 |
| dagri_leaves | fan | 1.53 | 1.93 | 0.88 | 0.97 |
| dagri_leaves | layered | 1.23 | 1.96 | 1.05 | 1.02 |
| dagri_leaves | dense | 1.19 | - | 1.04 | 0.99 |
| dagri_leaves | parallel | 1.29 | 1.94 | 1.25 | 0.97 |
| dagri_topo_order | chain | 1.69 | 1.94 | 1.18 | 0.98 |
| dagri_topo_order | fan | 1.57 | 1.95 | 0.99 | 0.98 |
| dagri_topo_order | layered | 1.46 | 1.97 | 1.20 | 1.02 |
| dagri_topo_order | dense | - | - | 1.15 | 0.99 |
| dagri_topo_order | parallel | 1.38 | 1.94 | 1.34 | 1.03 |
| dagri_topo_order_subset | chain | 1.49 | 1.93 | 1.41 | 0.98 |
| dagri_topo_order_subset | fan | 1.41 | 1.94 | 1.01 | 0.98 |
| dagri_topo_order_subset | layered | 1.55 | 1.97 | 1.20 | 1.01 |
| dagri_topo_order_subset | dense | - | - | 1.07 | 0.99 |
| dagri_topo_order_subset | parallel | 1.39 | 1.94 | 1.05 | 1.04 |
| dagri_topo_order_cycle | chain | - | - | 1.05 | 0.98 |
| dagri_topo_order_cycle | fan | 1.44 | 1.92 | 0.96 | 0.98 |
| dagri_topo_order_cycle | layered | 1.67 | - | 1.16 | 1.00 |
| dagri_topo_order_cycle | dense | - | - | 1.03 | 0.99 |
| dagri_topo_order_cycle | parallel | - | - | 0.95 | 1.03 |
| dagri_recompute_state | chain | 1.68 | 1.94 | 1.13 | 0.98 |
| dagri_recompute_state | fan | 1.29 | 1.95 | 1.10 | 0.98 |
| dagri_recompute_state | layered | 1.31 | 2.05 | 1.18 | 1.00 |
| dagri_recompute_state | dense | - | - | 1.14 | 1.03 |
| dagri_recompute_state | parallel | 1.28 | 2.02 | 1.04 | 1.03 |
| dagri_eligible | chain | 1.64 | 1.93 | 1.08 | 0.97 |
| dagri_eligible | fan | 1.92 | 1.93 | 0.92 | 0.97 |
| dagri_eligible | layered | 1.43 | 1.97 | 1.11 | 1.02 |
| dagri_eligible | dense | 1.14 | - | 1.03 | 0.99 |
| dagri_eligible | parallel | 1.36 | 1.94 | 1.23 | 0.98 |
| dagri_blocked | chain | 1.53 | 1.93 | 1.06 | 0.98 |
| dagri_blocked | fan | 1.75 | 1.93 | 0.94 | 0.98 |
| dagri_blocked | layered | 1.33 | 1.97 | 0.92 | 1.02 |
| dagri_blocked | dense | 0.89 | - | 1.11 | 0.99 |
| dagri_blocked | parallel | 1.10 | 1.94 | 1.01 | 0.98 |
| dagri_terminal | chain | 1.32 | 1.94 | 1.17 | 0.98 |
| dagri_terminal | fan | 1.55 | 1.94 | 0.99 | 0.98 |
| dagri_terminal | layered | 1.38 | 1.97 | 1.08 | 1.02 |
| dagri_terminal | dense | - | - | 0.95 | 0.99 |
| dagri_terminal | parallel | 1.35 | 1.94 | 1.00 | 1.04 |
| dagri_terminal_targets | chain | 1.37 | 1.96 | 1.20 | 0.98 |
| dagri_terminal_targets | fan | 1.41 | 1.94 | 1.00 | 0.97 |
| dagri_terminal_targets | layered | 1.30 | 1.95 | 1.23 | 1.02 |
| dagri_terminal_targets | dense | - | - | 1.06 | 0.99 |
| dagri_terminal_targets | parallel | 1.19 | 1.95 | 1.15 | 1.04 |
| dagri_plan | chain | 1.90 | - | 1.04 | 1.04 |
| dagri_plan | fan | 1.53 | - | 1.05 | 1.04 |
| dagri_plan | layered | - | - | 1.25 | 1.02 |
| dagri_plan | dense | - | - | 0.92 | 1.00 |
| dagri_plan | parallel | 1.23 | - | 1.09 | 1.04 |
| dagri_plan_targets_holds | chain | 1.94 | - | 1.01 | 1.04 |
| dagri_plan_targets_holds | fan | 1.38 | 1.94 | 1.02 | 0.98 |
| dagri_plan_targets_holds | layered | - | - | 1.17 | 1.04 |
| dagri_plan_targets_holds | dense | - | - | 1.01 | 1.02 |
| dagri_plan_targets_holds | parallel | 1.23 | - | 1.25 | 1.04 |
| dagri_order_edges | chain | 0.94 | 1.00 | 1.19 | 1.00 |
| dagri_order_edges | fan | 1.04 | 1.00 | 1.10 | 1.00 |
| dagri_order_edges | layered | 1.15 | 1.01 | 1.06 | 1.00 |
| dagri_order_edges | dense | 1.14 | 1.01 | 1.13 | 1.01 |
| dagri_order_edges | parallel | 0.98 | 1.00 | 0.93 | 1.00 |
| dagri_edge_ids | chain | 1.18 | 0.97 | 1.31 | 0.97 |
| dagri_edge_ids | fan | 1.25 | 0.97 | 1.24 | 0.97 |
| dagri_edge_ids | layered | 1.12 | 0.98 | 1.00 | 1.06 |
| dagri_edge_ids | dense | 0.94 | 0.98 | 1.25 | 0.98 |
| dagri_edge_ids | parallel | 1.12 | 1.05 | 1.07 | 0.97 |
| dagri_graph_diff | chain | 1.09 | 1.91 | 1.12 | 1.05 |
| dagri_graph_diff | fan | 0.89 | 1.91 | 1.29 | 1.05 |
| dagri_graph_diff | layered | 0.78 | 1.94 | 1.13 | 1.00 |
| dagri_graph_diff | dense | 1.57 | - | 1.26 | 1.01 |
| dagri_graph_diff | parallel | 0.61 | 1.92 | 1.13 | 1.05 |
| dagri_graph_diff_values | chain | 1.13 | 1.91 | 1.29 | 1.05 |
| dagri_graph_diff_values | fan | 1.27 | 1.91 | 1.27 | 1.05 |
| dagri_graph_diff_values | layered | 0.94 | 1.94 | 1.23 | 1.00 |
| dagri_graph_diff_values | dense | 1.51 | - | 1.06 | 1.01 |
| dagri_graph_diff_values | parallel | 1.17 | 1.92 | 1.13 | 1.05 |
| dagri_nodes_df | chain | 1.78 | 1.93 | 1.14 | 1.04 |
| dagri_nodes_df | fan | 1.68 | 1.93 | 1.11 | 1.04 |
| dagri_nodes_df | layered | 0.99 | 1.97 | 0.90 | 1.02 |
| dagri_nodes_df | dense | 1.39 | - | 1.06 | 0.99 |
| dagri_nodes_df | parallel | 0.79 | 1.94 | 1.10 | 1.03 |
| dagri_edges_df | chain | 1.79 | 1.93 | 1.30 | 0.98 |
| dagri_edges_df | fan | 1.83 | 1.93 | 1.18 | 0.98 |
| dagri_edges_df | layered | 0.99 | 1.96 | 0.84 | 1.01 |
| dagri_edges_df | dense | 1.30 | - | 0.95 | 1.04 |
| dagri_edges_df | parallel | 0.93 | 1.94 | 1.01 | 1.03 |
| dagri_gates_df | chain | 1.94 | 1.94 | 1.30 | 0.97 |
| dagri_gates_df | fan | 1.57 | 1.94 | 1.13 | 0.97 |
| dagri_gates_df | layered | 1.14 | 1.97 | 1.13 | 1.02 |
| dagri_gates_df | dense | 1.58 | - | 0.94 | 0.99 |
| dagri_gates_df | parallel | 0.93 | 1.94 | 0.97 | 0.98 |
| dagri_mermaid | chain | 1.06 | 1.96 | 1.35 | 1.12 |
| dagri_mermaid | fan | 1.25 | 1.96 | 1.23 | 1.04 |
| dagri_mermaid | layered | 1.25 | 1.99 | 0.89 | 0.99 |
| dagri_mermaid | dense | - | - | 1.11 | 1.01 |
| dagri_mermaid | parallel | 1.07 | 1.97 | 1.11 | 1.04 |
| print_graph | chain | -0.15 | 0.00 | 0.20 | 0.00 |
| print_graph | fan | -0.04 | 0.00 | 0.22 | 0.00 |
| print_graph | layered | -0.17 | 0.00 | 0.01 | 0.00 |
| print_graph | dense | -0.26 | 0.00 | 0.44 | 0.00 |
| print_graph | parallel | 0.30 | 0.00 | 0.05 | 0.00 |
| print_plan | chain | -0.13 | - | 0.02 | - |
| print_plan | fan | -0.00 | - | -0.06 | - |
| print_plan | layered | -0.07 | - | -0.27 | - |
| print_plan | dense | 0.10 | - | 0.01 | - |
| print_plan | parallel | -0.05 | - | -0.03 | - |
| dagri_add_node | chain | 1.89 | 1.93 | 1.38 | 0.98 |
| dagri_add_node | fan | 1.65 | 1.93 | 1.04 | 0.98 |
| dagri_add_node | layered | 0.81 | 1.97 | 0.82 | 1.02 |
| dagri_add_node | dense | 1.38 | - | 1.15 | 0.99 |
| dagri_add_node | parallel | 0.89 | 1.94 | 1.01 | 0.98 |
| dagri_update_node | chain | 1.92 | 1.93 | 1.25 | 0.97 |
| dagri_update_node | fan | 1.85 | 1.93 | 0.93 | 0.97 |
| dagri_update_node | layered | 0.99 | 1.97 | 0.75 | 1.02 |
| dagri_update_node | dense | 1.38 | - | 1.09 | 0.99 |
| dagri_update_node | parallel | 1.13 | 1.94 | 0.84 | 0.98 |
| dagri_remove_node | chain | 1.74 | 1.93 | 1.06 | 0.98 |
| dagri_remove_node | fan | 1.78 | 1.93 | 1.24 | 0.98 |
| dagri_remove_node | layered | 1.26 | 1.96 | 0.85 | 1.02 |
| dagri_remove_node | dense | 1.48 | - | 1.12 | 1.00 |
| dagri_remove_node | parallel | 1.37 | 1.93 | 0.92 | 1.03 |
| dagri_add_edge | chain | 1.04 | 1.93 | 1.10 | 0.98 |
| dagri_add_edge | fan | 1.20 | 1.94 | 1.08 | 0.98 |
| dagri_add_edge | layered | 1.03 | 1.97 | 0.93 | 1.02 |
| dagri_add_edge | dense | 1.54 | - | 1.14 | 0.99 |
| dagri_add_edge | parallel | 0.78 | 1.94 | 0.97 | 1.03 |
| dagri_update_edge | chain | 1.90 | 1.93 | 1.27 | 0.97 |
| dagri_update_edge | fan | 1.78 | 1.93 | 1.17 | 0.97 |
| dagri_update_edge | layered | 1.02 | 1.97 | 0.67 | 1.02 |
| dagri_update_edge | dense | 1.35 | - | 0.97 | 1.00 |
| dagri_update_edge | parallel | 0.87 | 1.94 | 0.84 | 0.98 |
| dagri_remove_edge | chain | 1.94 | 1.93 | 1.06 | 0.98 |
| dagri_remove_edge | fan | 1.91 | 1.93 | 1.13 | 0.98 |
| dagri_remove_edge | layered | 1.04 | 1.97 | 0.77 | 1.01 |
| dagri_remove_edge | dense | 1.46 | - | 0.99 | 1.00 |
| dagri_remove_edge | parallel | 1.07 | 1.94 | 0.97 | 0.99 |
| dagri_add_gate | chain | 2.01 | 1.94 | 0.94 | 0.97 |
| dagri_add_gate | fan | 1.98 | 1.94 | 1.22 | 0.97 |
| dagri_add_gate | layered | 1.03 | 1.97 | 0.84 | 1.02 |
| dagri_add_gate | dense | 1.54 | - | 0.98 | 1.00 |
| dagri_add_gate | parallel | 1.02 | 1.94 | 1.36 | 0.98 |
| dagri_update_gate | chain | 1.95 | 1.94 | 1.07 | 0.97 |
| dagri_update_gate | fan | 1.79 | 1.94 | 1.12 | 0.97 |
| dagri_update_gate | layered | 1.35 | 1.97 | 0.88 | 1.02 |
| dagri_update_gate | dense | 1.41 | - | 1.00 | 0.99 |
| dagri_update_gate | parallel | 1.27 | 1.94 | 1.29 | 0.98 |
| dagri_resolve_gate | chain | 1.96 | 1.94 | 1.04 | 0.97 |
| dagri_resolve_gate | fan | 1.80 | 1.94 | 1.16 | 0.97 |
| dagri_resolve_gate | layered | 1.13 | 1.97 | 0.96 | 1.02 |
| dagri_resolve_gate | dense | 1.09 | - | 1.06 | 0.99 |
| dagri_resolve_gate | parallel | 1.11 | 1.94 | 1.05 | 0.98 |
| dagri_reopen_gate | chain | 1.91 | 1.94 | 0.91 | 0.97 |
| dagri_reopen_gate | fan | 1.90 | 1.94 | 1.24 | 0.97 |
| dagri_reopen_gate | layered | 1.51 | 1.97 | 0.76 | 1.02 |
| dagri_reopen_gate | dense | 1.15 | - | 1.28 | 0.99 |
| dagri_reopen_gate | parallel | 1.45 | 1.94 | 0.96 | 0.98 |
| dagri_remove_gate | chain | 1.79 | 1.94 | 1.13 | 0.97 |
| dagri_remove_gate | fan | 1.90 | 1.94 | 1.04 | 0.97 |
| dagri_remove_gate | layered | 1.00 | 1.97 | 0.69 | 1.02 |
| dagri_remove_gate | dense | 1.20 | - | 1.14 | 0.99 |
| dagri_remove_gate | parallel | 1.36 | 1.94 | 0.89 | 0.98 |
| build_by_edits | chain | 2.27 | - | 1.73 | 2.02 |
