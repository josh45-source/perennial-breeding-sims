# Check the regrowth model against published yields of the perennial variety PR23.
#
# Run from the rice/ folder:  Rscript 05_validate.R
# Writes results/validation.csv, validation_errors.csv and validation.png
# Needs only base R. It compares both growing sites in settings.R.
#
# What is compared: PR23 yield divided by the yield of annual rice replanted
# beside it in the same season, relative to the first harvest. This removes the
# differences between seasons and years, which the model does not include.
#
# What is not tested: yield in t/ha (the model uses Laos yields), and the genetic
# part of the model. PR23's survival is taken from the trial, not predicted.

source("../shared/perennial.R")
source("settings.R")
growing_sites <- sites   # the growing sites in settings.R

pr23 <- read.csv("data/pr23_yunnan.csv")
pr23$ratio    <- pr23$pr23_yield / pr23$annual_yield
pr23$observed <- pr23$ratio / ave(pr23$ratio, pr23$site, FUN = function(x) x[1])
trials <- split(pr23, factor(pr23$site, c("Mengzhe", "Menglian", "Xinping")))

# Regrowth ability that gives the plant loss measured at a site.
measured_ability <- function(d) {
  n <- nrow(d)
  qnorm((d$plants_regrown[n] / 100)^(1 / (d$harvest[n] - 1)))
}

# Yield of one line relative to its first harvest. A very large plot is used so
# that chance has almost no effect.
predict_line <- function(ability, n_harvests, site, ageing = 0) {
  s <- modifyList(settings, list(
    years = n_harvests, harvests_per_year = 1, reps = 1, plants_per_rep = 1e7,
    kept_intercept = site$kept_intercept, vigour_loss = site$vigour_loss, ageing = ageing))
  set.seed(s$seed)
  follow_harvests("PR23", 1, ability, s)
}
predict_site <- function(d, site) predict_line(measured_ability(d), nrow(d), site)

error <- function(predicted, observed) sqrt(mean((predicted - observed)[-1]^2))

# Fit two settings at Mengzhe only, then test them at the other two sites.
fit <- optim(c(0, 0.1), function(p)
  error(predict_site(trials$Mengzhe, list(kept_intercept = p[1], vigour_loss = p[2]))$yield,
        trials$Mengzhe$observed))$par
fitted <- list(kept_intercept = round(fit[1], 2), vigour_loss = round(fit[2], 2))
if (!isTRUE(all.equal(fitted, growing_sites$irrigated[names(fitted)])))
  stop("In 01_estimate.R, set regrowth_kept_intercept_irrigated to ", fitted$kept_intercept,
       " and regrowth_vigour_loss_irrigated to ", fitted$vigour_loss)

out <- do.call(rbind, lapply(trials, function(d) {
  laos      <- predict_site(d, growing_sites$laos)
  irrigated <- predict_site(d, fitted)
  data.frame(site = d$site, harvest = d$harvest, season = d$season,
             observed = d$observed, laos = laos$yield, irrigated = irrigated$yield,
             plants_observed = d$plants_regrown / 100, plants_model = laos$stand)
}))
errors <- do.call(rbind, lapply(split(out, factor(out$site, names(trials))), function(d)
  data.frame(site = d$site[1],
             used_for_fitting = d$site[1] == "Mengzhe",
             observed_mean = mean(d$observed[-1]),
             laos_mean      = mean(d$laos[-1]),
             irrigated_mean = mean(d$irrigated[-1]),
             laos_error      = error(d$laos, d$observed),
             irrigated_error = error(d$irrigated, d$observed))))

# Would ageing, which also kills plants, do as well as loss of vigour? Fitted at
# Mengzhe to yield and plants.
d <- trials$Mengzhe
aged <- optim(c(2, -0.4, 0.05), function(p) {
  m <- predict_line(p[1], nrow(d), list(kept_intercept = p[2], vigour_loss = 0), p[3])
  sum((m$yield - d$observed)^2) + sum((m$stand - d$plants_regrown / 100)^2)
})$par
errors$ageing_error <- sapply(trials, function(d)
  error(predict_line(aged[1], nrow(d), list(kept_intercept = aged[2], vigour_loss = 0),
                     aged[3])$yield, d$observed))

round_all <- function(x) { n <- sapply(x, is.numeric); x[n] <- lapply(x[n], round, 3); x }
dir.create("results", showWarnings = FALSE)
write.csv(round_all(out), "results/validation.csv", row.names = FALSE)
write.csv(round_all(errors), "results/validation_errors.csv", row.names = FALSE)
cat("kept_intercept, Laos:", growing_sites$laos$kept_intercept, " irrigated, fitted at Mengzhe:", fitted$kept_intercept,
    " vigour_loss:", fitted$vigour_loss, "\n")
cat("With ageing: ability", round(aged[1], 2), " kept_intercept", round(aged[2], 2),
    " ageing", round(aged[3], 2), "\n")
print(round_all(errors), row.names = FALSE)

# --- Figure ------------------------------------------------------------------
series  <- c("observed", "laos", "irrigated")
labels  <- c("PR23 in the field", "Model, Laos setting", "Model, irrigated setting")
colours <- c("#191919", "#f47230", "#257de0")
symbols <- c(16, 17, 15)
png("results/validation.png", width = 2200, height = 1000, res = 200)
layout(rbind(1:3, 4), heights = c(6, 1))
par(mar = c(4, 3.5, 3, 1), family = "sans")
for (name in names(trials)) {
  d <- out[out$site == name, ]
  plot(NA, xlim = c(1, 10), ylim = c(0, 1.2), axes = FALSE, xlab = "Harvest", ylab = "",
       main = paste0(name, if (name == "Mengzhe") " (used to fit)" else " (test)"),
       adj = 0, font.main = 1, col.lab = "#666666", col.main = "#191919")
  grid(nx = NA, ny = NULL, col = "#e6e6e6", lty = 1)
  axis(1, at = 1:10, lwd = 0, col.axis = "#666666")
  axis(2, lwd = 0, las = 1, col.axis = "#666666")
  for (k in 1:3) lines(d$harvest, d[[series[k]]], type = "o", col = colours[k],
                       pch = symbols[k], lwd = 2, cex = 1.2)
}
par(mar = c(0, 0, 0, 0))
plot.new()
legend("center", labels, col = colours, pch = symbols, lwd = 2, pt.cex = 1.2,
       horiz = TRUE, bty = "n", text.col = "#191919")
invisible(dev.off())
