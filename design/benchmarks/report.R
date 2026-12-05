# Summarise one or two benchmark CSVs written by bench.R.
#
# Usage:
#
#   Rscript design/benchmarks/report.R before.csv [after.csv] > report.md
#
# For every (operation, shape, V) row it prints the median time and the
# memory allocated per call, for one run or side by side for two. For every
# (operation, shape) it prints the growth exponent: the slope of log(time)
# against log(V) between the two largest sizes that both finished, so 1 means
# linear and 2 quadratic. Every shape has E proportional to V (`dense` has
# 25 edges per node once it has more than 25 nodes), so the exponent reads
# the same against V + E.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1 || length(args) > 2) {
  stop("usage: report.R before.csv [after.csv]")
}
runs <- lapply(args, utils::read.csv, stringsAsFactors = FALSE)
labels <- if (length(runs) == 2) c("before", "after") else "time"

fmt_time <- function(x, status) {
  out <- ifelse(
    is.na(x), "-",
    ifelse(
      x < 1e-3, sprintf("%.0f µs", x * 1e6),
      ifelse(x < 1, sprintf("%.1f ms", x * 1e3), sprintf("%.2f s", x))
    )
  )
  out[status == "timeout"] <- paste0("> ", sprintf("%.0f s", x[status == "timeout"]))
  out[status == "skipped"] <- "skipped"
  out[status == "error"] <- "error"
  out
}

fmt_mem <- function(x) {
  ifelse(
    is.na(x), "-",
    ifelse(
      x < 1e3, sprintf("%.0f B", x),
      ifelse(x < 1e6, sprintf("%.0f kB", x / 1e3), sprintf("%.1f MB", x / 1e6))
    )
  )
}

# Slope of log(y) on log(V) between the two largest sizes with values.
growth <- function(v, y, status) {
  ok <- status == "ok" & !is.na(y) & y > 0
  v <- v[ok]
  y <- y[ok]
  if (length(v) < 2) {
    return(NA_real_)
  }
  o <- order(v)
  v <- v[o]
  y <- y[o]
  k <- length(v)
  log(y[k] / y[k - 1]) / log(v[k] / v[k - 1])
}

fmt_growth <- function(x) ifelse(is.na(x), "-", sprintf("%.2f", x))

key <- function(run) paste(run$op, run$shape, run$V)
# Every (operation, shape, V) that either run measured, in first-run order;
# sizes only the second run reached are listed too.
cols <- c("op", "shape", "V", "E")
base <- unique(do.call(rbind, lapply(runs, function(run) run[, cols])))
ops <- unique(base$op)

cat("| operation | shape | V | E |")
for (l in labels) cat(sprintf(" %s | mem %s |", l, l))
cat("\n|---|---|---:|---:|")
for (l in labels) cat("---:|---:|")
cat("\n")
for (op in ops) {
  rows <- base[base$op == op, ]
  rows <- rows[order(match(rows$shape, unique(base$shape)), rows$V), ]
  for (i in seq_len(nrow(rows))) {
    r <- rows[i, ]
    cat(sprintf("| %s | %s | %d | %d |", r$op, r$shape, r$V, r$E))
    for (run in runs) {
      hit <- run[key(run) == key(r), ]
      if (nrow(hit) == 0) {
        cat(" - | - |")
      } else {
        cat(sprintf(" %s | %s |", fmt_time(hit$time_s, hit$status), fmt_mem(hit$mem_bytes)))
      }
    }
    cat("\n")
  }
}

cat(paste0(
  "\nGrowth exponent of time (and of allocated memory) in V ",
  "between the two largest finished sizes\n\n"
))
cat("| operation | shape |")
for (l in labels) cat(sprintf(" time %s | mem %s |", l, l))
cat("\n|---|---|")
for (l in labels) cat("---:|---:|")
cat("\n")
for (op in ops) {
  for (shape in unique(base$shape[base$op == op])) {
    cat(sprintf("| %s | %s |", op, shape))
    for (run in runs) {
      rows <- run[run$op == op & run$shape == shape, ]
      cat(sprintf(
        " %s | %s |",
        fmt_growth(growth(rows$V, rows$time_s, rows$status)),
        fmt_growth(growth(rows$V, rows$mem_bytes, rows$status))
      ))
    }
    cat("\n")
  }
}
