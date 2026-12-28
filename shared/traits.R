# Two genetic traits that differ between an annual and a perennial parent group.
# Needs AlphaSimR.
#
# Each gene affects first-crop yield and regrowth ability. Its two effects have
# two parts:
#   1. A random part. Its variances and its correlation between the traits are
#      set by the user, and hold exactly in the reference lines.
#   2. A parent part, in proportion to how much more common an allele is in one
#      parent group. It makes the parent averages match the settings.
# The annual group brings yield and the perennial group brings regrowth, so in
# their offspring the second part pulls the correlation down. Recombination can
# break that part of the link, but not the first part.
#
# By default the parent part is spread over all genes. With large_genes, a few genes
# carry large_share of the parents' difference in regrowth, and do not affect yield
# any more than other genes do.

# reference, annual, perennial: gene dosages (0, 1, 2), one row per plant and
#   one named column per gene
# annual_mean, perennial_mean: averages for c(yield, regrowth)
# variance: variances of the random part for c(yield, regrowth)
# large_genes, large_share: see above
# chromosome: chromosome of each gene. Large genes are put on different ones
# Returns the effect of each gene on both traits, and the two intercepts.
make_effects <- function(reference, annual, perennial, annual_mean, perennial_mean,
                         variance, correlation, large_genes = 0, large_share = 0,
                         chromosome = seq_len(ncol(reference))) {
  stopifnot(abs(correlation) <= 1, variance > 0)
  n_genes <- ncol(reference)

  # Random part: rescale so that variances and correlation are exact.
  a  <- matrix(rnorm(2 * n_genes), n_genes)
  g  <- scale(reference, scale = FALSE) %*% a
  a1 <- a[, 1] / sd(g[, 1])
  b  <- cov(g[, 1], g[, 2]) / var(g[, 1])
  a2 <- (a[, 2] - b * a[, 1]) / sd(g[, 2] - b * g[, 1])
  a  <- cbind(a1 * sqrt(variance[1]),
              (correlation * a1 + sqrt(1 - correlation^2) * a2) * sqrt(variance[2]))

  # Parent part: close whatever gap the random part leaves.
  gap <- colMeans(annual) - colMeans(perennial)
  large <- integer(0)
  if (large_genes > 0) {
    # Genes at which the two parent groups differ most, one per chromosome.
    ranked <- order(-abs(gap), runif(n_genes))
    large  <- ranked[!duplicated(chromosome[ranked])][seq_len(large_genes)]
    stopifnot(!anyNA(large), abs(gap[large]) > 1)
    a[large, 2] <- a[large, 2] +
      large_share * (annual_mean[2] - perennial_mean[2]) / (large_genes * gap[large])
  }
  for (k in 1:2) {
    missing <- annual_mean[k] - perennial_mean[k] - sum(gap * a[, k])
    a[, k]  <- a[, k] + gap * missing / sum(gap^2)
  }

  # AlphaSimR codes dosages 0, 1, 2 as -1, 0, 1.
  intercept <- annual_mean - colSums((colMeans(annual) - 1) * a)
  dimnames(a) <- list(colnames(reference), c("yield", "regrowth"))
  list(effects = a, intercept = intercept, large = large)
}

# Add both traits to the simulation parameters. Populations made before this need
# resetPop() to get genetic values; force = TRUE lets AlphaSimR accept them.
add_traits <- function(SP, made) {
  for (k in colnames(made$effects)) {
    SP$importTrait(markerNames = rownames(made$effects), addEff = made$effects[, k],
                   intercept = made$intercept[[match(k, colnames(made$effects))]], name = k,
                   force = TRUE)
  }
  invisible(SP)
}
