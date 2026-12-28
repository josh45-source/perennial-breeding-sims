# Survival, regrowth and yield of a perennial crop over repeated harvests.
# Uses only base R, so it works for any crop.
#
# Each line has two genetic values:
#   first_yield  yield of the planted crop
#   ability      regrowth ability, a normal score: a plant survives from one
#                harvest to the next with probability pnorm(ability)

# Fraction of first-crop yield given by a regrown crop with a full stand.
fraction_kept <- function(ability, intercept, slope) {
  pnorm(intercept + slope * ability)
}

# Effect of lost plants on yield: none until the stand drops below full_stand,
# then in proportion to the plants left.
stand_effect <- function(stand, full_stand) {
  pmin(stand / full_stand, 1)
}

# Follow every line from planting through all harvests, with no replanting.
# Returns one row per line and harvest:
#   stand     share of the original plants alive, averaged over replicates
#   yield     yield without trial error, given the plants that survived
#   recorded  yield as a trial would record it, averaged over replicates
follow_harvests <- function(id, first_yield, ability, s) {
  n          <- length(id)
  n_harvests <- s$years * s$harvests_per_year
  stopifnot(length(first_yield) == n, length(ability) == n, n_harvests >= 1)
  first_yield <- pmax(first_yield, 0)

  alive <- matrix(s$plants_per_rep, n, s$reps)
  out   <- vector("list", n_harvests)
  for (h in seq_len(n_harvests)) {
    kept <- rep(1, n)
    if (h > 1) {
      ability_now <- ability - s$ageing * (h - 2)
      alive[] <- rbinom(n * s$reps, alive, rep(pnorm(ability_now), s$reps))
      # Older plants also lose vigour: they yield less, but survive as before.
      kept    <- fraction_kept(ability_now, s$kept_intercept - s$vigour_loss * (h - 2),
                               s$kept_slope)
    }
    stand  <- alive / s$plants_per_rep
    effect <- kept * stand_effect(stand, s$full_yield_stand)

    # Trial noise shrinks with the crop, so a dead plot records zero.
    gxe   <- rnorm(n, 0, sqrt(s$gxe_variance))
    error <- matrix(rnorm(n * s$reps, 0, sqrt(s$error_variance)), n)
    out[[h]] <- data.frame(
      id       = id,
      harvest  = h,
      year     = (h - 1) %/% s$harvests_per_year + 1,
      stand    = rowMeans(stand),
      yield    = first_yield * rowMeans(effect),
      recorded = rowMeans(pmax(first_yield + gxe + error, 0) * effect)
    )
  }
  do.call(rbind, out)
}
