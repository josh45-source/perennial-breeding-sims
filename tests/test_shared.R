# Quick checks of the functions in shared/. Needs only base R.
# Run from the repository folder:  Rscript tests/test_shared.R

source("shared/perennial.R")
source("shared/traits.R")
source("shared/genomic.R")
near <- function(x, y, tolerance = 1e-8) all(abs(x - y) < tolerance)

base <- list(years = 5, harvests_per_year = 1, reps = 3, plants_per_rep = 100,
             kept_intercept = -1.25, kept_slope = 0.6, ageing = 0, vigour_loss = 0, full_yield_stand = 0.75,
             gxe_variance = 0.06, error_variance = 0.15)

# Lost plants cost nothing down to the threshold, then yield falls in proportion.
stopifnot(near(stand_effect(c(1, 0.75, 0.375, 0), 0.75), c(1, 1, 0.5, 0)))

# A plant that always survives and keeps all its yield never declines.
x <- follow_harvests("a", 2, 20, modifyList(base, list(kept_intercept = 20)))
stopifnot(nrow(x) == 5, near(x$stand, 1), near(x$yield, 2))

# A plant that never survives gives one crop only, and records zero afterwards.
x <- follow_harvests("a", 2, -20, base)
stopifnot(near(x$yield, c(2, 0, 0, 0, 0)), near(x$recorded[-1], 0))

# Survival follows pnorm(ability), and dead plants stay dead.
set.seed(1)
x <- follow_harvests(1:2000, rep(2, 2000), rep(1, 2000), base)
stand <- tapply(x$stand, x$harvest, mean)
stopifnot(near(stand, pnorm(1)^(0:4), 0.005))
stopifnot(all(tapply(x$stand, x$id, function(v) all(diff(v) <= 0))))

# Trial noise has the size that was set, and does not bias the first crop.
first <- x[x$harvest == 1, ]
stopifnot(near(mean(first$recorded), 2, 0.03), near(var(first$recorded), 0.06 + 0.15 / 3, 0.01))

# Ageing lowers survival from the second regrowth onwards.
set.seed(1)
aged <- follow_harvests(1:2000, rep(2, 2000), rep(1, 2000), modifyList(base, list(ageing = 0.5)))
aged <- tapply(aged$stand, aged$harvest, mean)
stopifnot(near(aged[2], pnorm(1), 0.005), near(aged[3], pnorm(1) * pnorm(0.5), 0.005))

# Loss of vigour lowers the yield of each regrown crop after the first, but not survival.
set.seed(1)
tired <- follow_harvests("a", 2, 20, modifyList(base, list(kept_intercept = 0, kept_slope = 0,
                                                           vigour_loss = 0.5)))
stopifnot(near(tired$yield, 2 * c(1, pnorm(-0.5 * 0:3))), near(tired$stand, 1))

# Two harvests a year give twice as many harvests, numbered in the right year.
x <- follow_harvests("a", 2, 1, modifyList(base, list(harvests_per_year = 2)))
stopifnot(nrow(x) == 10, x$year == rep(1:5, each = 2))

# Gene effects reproduce the parent averages, whatever the correlation.
genes <- 400
draw <- function(n, freq) {
  m <- matrix(rbinom(n * genes, 2, rep(freq, each = n)), n)
  colnames(m) <- paste0("g", seq_len(genes))
  m
}
annual    <- draw(20, rbeta(genes, 0.3, 0.3))
perennial <- draw(20, rbeta(genes, 0.3, 0.3))
reference <- draw(300, (colMeans(annual) + colMeans(perennial)) / 4)
for (r in c(-0.4, 0, 0.7)) {
  made  <- make_effects(reference, annual, perennial, c(3, -2.5), c(0.5, 2), c(0.16, 0.33), r)
  value <- function(m) sweep((m - 1) %*% made$effects, 2, made$intercept, "+")
  stopifnot(near(colMeans(value(annual)), c(3, -2.5)), near(colMeans(value(perennial)), c(0.5, 2)))
}

# The random part has exactly the variances and correlation that were set. Here
# the parents differ only at gene g1, which does not vary in the reference lines.
reference[, "g1"] <- 1
annual2 <- perennial2 <- annual
annual2[, "g1"] <- 2
perennial2[, "g1"] <- 0
for (r in c(-0.4, 0, 0.7)) {
  made <- make_effects(reference, annual2, perennial2, c(3, -2.5), c(0.5, 2), c(0.16, 0.33), r)
  g <- reference %*% made$effects
  stopifnot(near(diag(var(g)), c(0.16, 0.33)), near(cor(g)[1, 2], r))
}

# Large genes keep the parent averages and carry the share that was set.
made <- make_effects(reference, annual, perennial, c(3, -2.5), c(0.5, 2), c(0.16, 0.33), 0.3,
                     large_genes = 2, large_share = 0.8)
value <- function(m) sweep((m - 1) %*% made$effects, 2, made$intercept, "+")
stopifnot(length(made$large) == 2, near(colMeans(value(annual)), c(3, -2.5)),
          near(colMeans(value(perennial)), c(0.5, 2)))
gap   <- (colMeans(annual) - colMeans(perennial))[made$large]
stopifnot(near(sum(gap * made$effects[made$large, "regrowth"]) / (-2.5 - 2), 0.8, 0.1))

# Marker effects predict lines that were not used to estimate them, and predict
# nothing when the records are only noise.
set.seed(1)
markers <- matrix(rbinom(600 * 200, 2, 0.5), 600)
value   <- (markers %*% rnorm(200))[, 1]
record  <- value + rnorm(600, 0, sd(value) / 2)
old     <- 1:400
fit     <- fit_markers(markers[old, ], record[old])
guess   <- predict_markers(fit, markers[-old, ])
stopifnot(cor(guess, value[-old]) > 0.8, near(mean(guess), mean(value[-old]), sd(value) / 4))
noise   <- fit_markers(markers[old, ], rnorm(400))
stopifnot(sd(predict_markers(noise, markers[-old, ])) < 0.5)

# Gene diversity: 0.5 when both copies are equally common, 0 when all are the same.
stopifnot(near(gene_diversity(cbind(c(0, 2), c(1, 1))), 0.5), near(gene_diversity(cbind(c(2, 2))), 0))

cat("All checks passed\n")
