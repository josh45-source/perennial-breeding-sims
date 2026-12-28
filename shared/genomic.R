# Genomic prediction. Uses only base R, so it works for any crop.
#
# Ridge regression: every marker gets a small effect, and all effects share one
# variance. The balance between marker variance and noise is chosen by restricted
# maximum likelihood (REML).

# markers: dosages (0, 1, 2), one row per line and one column per marker
# y:       one record per line
# Returns the marker effects and what is needed to predict new lines.
fit_markers <- function(markers, y) {
  n <- nrow(markers)
  stopifnot(length(y) == n, n > 2, !anyNA(y))
  centre <- colMeans(markers)
  m <- sweep(markers, 2, centre)
  k <- tcrossprod(m) / ncol(m)

  # Remove the mean, then work with independent contrasts.
  e      <- eigen(k, symmetric = TRUE)
  keep   <- seq_len(n - 1)               # centred markers leave one empty dimension
  values <- pmax(e$values[keep], 0)
  z      <- crossprod(e$vectors[, keep], y - mean(y))[, 1]
  reml   <- function(log_ratio) {        # ratio of noise to marker variance
    v <- values + exp(log_ratio)
    (n - 1) * log(sum(z^2 / v)) + sum(log(v))
  }
  size   <- log(mean(values))
  ratio  <- exp(optimize(reml, size + c(-10, 10))$minimum)
  effect <- crossprod(m, e$vectors[, keep] %*% (z / (values + ratio)))[, 1] / ncol(m)
  list(effects = effect, centre = centre, mean = mean(y))
}

predict_markers <- function(fit, markers) {
  fit$mean + (sweep(markers, 2, fit$centre) %*% fit$effects)[, 1]
}

# Expected heterozygosity: the chance that two random copies of a marker differ.
gene_diversity <- function(markers) {
  p <- colMeans(markers) / 2
  mean(2 * p * (1 - p))
}
