# Starting values for the perennial rice simulation.
#
# Reads   data/laos_trials.csv, data/yunnan_2012_2013.csv, data/yunnan_2014_2017.csv
#         (credit and known problems: data/README.md)
# Writes  parameters.csv
# Run from the rice/ folder:  Rscript 01_estimate.R
# Needs only R and nlme, which is installed with R.

library(nlme)

d <- read.csv("data/laos_trials.csv", na.strings = c("M", "n.a."))
d <- d[order(d$Env, d$Entry, d$Rep), ]
for (v in c("Env", "Entry", "Rep")) d[[v]] <- factor(d[[v]])

# --- Check the known problems in the data ------------------------------------
yield_in  <- function(env) d$Yield[d$Env == env]
ratoon_in <- function(env) d$Ratoon[d$Env == env]
# Phonengam 2012 (4) repeats Phonengam 2011 (2), so its yields are not used.
stopifnot(all(abs(yield_in(2) - yield_in(4)) < 0.011, na.rm = TRUE))
# Regrowth at Na Pok (5) is Phonengam (4) minus 2 or 0: use line averages only.
stopifnot(all((ratoon_in(4) - ratoon_in(5)) %in% c(0, 2)))

# RD23 (entry 13) is annual and was sown again in 2012.
lines12   <- droplevels(d[d$Entry != "13", ])
first     <- droplevels(subset(lines12, Env %in% 1:3 & !is.na(Yield)))
regrowth  <- droplevels(subset(lines12, Env == 5 & !is.na(Yield)))

# --- First-crop yield: 12 lines, three sites, 2011 ---------------------------
fit1 <- lme(Yield ~ Env / Rep, random = ~ 1 | Entry / Env, data = first)
ci1  <- intervals(fit1, which = "var-cov")
v_g  <- unlist(ci1$reStruct$Entry)^2      # lower, estimate, upper
v_ge <- unlist(ci1$reStruct$Env)^2
v_e  <- unname(ci1$sigma)^2
H2_plot <- v_g[2] / (v_g[2] + v_ge[2] + v_e[2])
H2_mean <- v_g[2] / (v_g[2] + v_ge[2] / 3 + v_e[2] / 9)

# --- Regrowth yield: 10 lines, one site, 2012 --------------------------------
fit2 <- lme(Yield ~ Rep, random = ~ 1 | Entry, data = regrowth)
v_r  <- unlist(intervals(fit2, which = "var-cov")$reStruct$Entry)^2

# --- Line averages and how they are linked -----------------------------------
line_ids <- levels(lines12$Entry)
adjusted <- lm(Yield ~ Entry + Env, data = first)   # line 1 is missing at one site
yield1   <- predict(adjusted, data.frame(Entry = line_ids, Env = "1"))
yield2   <- tapply(regrowth$Yield, factor(regrowth$Entry, line_ids), mean)
survival <- tapply(lines12$Ratoon, lines12$Entry, mean, na.rm = TRUE)

link <- function(x, y) { ct <- cor.test(x, y); c(ct$conf.int[1], ct$estimate, ct$conf.int[2]) }
r_yield_survival  <- link(yield1, survival)
r_yield_regrowth  <- link(yield1, yield2)
r_regrow_survival <- link(yield2, survival)

v_s <- var(survival)
v_s <- c(11 * v_s / qchisq(0.975, 11), v_s, 11 * v_s / qchisq(0.025, 11))

# --- Values on the scale the simulation uses ---------------------------------
# Regrowth ability is a normal score r. A plant survives with probability
# pnorm(r). A regrown crop keeps the fraction pnorm(intercept + slope * r) of
# first-crop yield. Survival of 100% is set to 99.5% so that r is finite.
annual_yield <- mean(d$Yield[d$Entry == "13" & d$Env %in% 1:3])
ability      <- qnorm(pmin(survival, 99.5) / 100)
v_a          <- var(ability)
v_a          <- c(11 * v_a / qchisq(0.975, 11), v_a, 11 * v_a / qchisq(0.025, 11))
napok        <- tapply(first$Yield[first$Env == 3], factor(first$Entry[first$Env == 3], line_ids), mean)
kept         <- yield2 / napok            # same site, 2012 over 2011, 10 lines
fit3         <- lm(qnorm(kept) ~ ability)
ci3          <- confint(fit3)
kept_mean    <- mean(yield2[!is.na(kept)]) / mean(napok[!is.na(kept)])

# Phonengam in 2012 was close to a crop failure. The file has no usable yields for
# it, so this uses the average published by Samson et al. (2018), 0.17 t/ha.
phonengam      <- first$Yield[first$Env == 2]
kept_mean_poor <- 0.17 / mean(phonengam)

# --- Yunnan, China: irrigated trials with two harvests a year ----------------
# Used only for first-crop yields, annual rice and the link between yield and
# survival. The yield kept by regrown crops still comes from PR23, below.
yunnan <- function(file) {
  x <- read.csv(file, na.strings = c("NA", "M"))
  for (v in c("Env", "Entry", "Rep")) x[[v]] <- factor(x[[v]])
  x
}
y12 <- yunnan("data/yunnan_2012_2013.csv")
y14 <- yunnan("data/yunnan_2014_2017.csv")

# Variances: 21 perennial lines (TZ is left out, see data/README.md) at three
# sites, first crops of the 2012 dry season.
y12    <- droplevels(y12[y12$Entry != "TZ", ])
first3 <- droplevels(subset(y12, Env %in% c("J2D", "M2D", "S2D") & !is.na(Yield)))
fit4   <- lme(Yield ~ Env, random = ~ 1 | Entry / Env, data = first3)
ci4    <- intervals(fit4, which = "var-cov")
v_g_irrigated  <- unlist(ci4$reStruct$Entry)^2
v_ge_irrigated <- unlist(ci4$reStruct$Env)^2
v_e_irrigated  <- unname(ci4$sigma)^2

# Annual rice: RD23 (G7), averages over seven first crops and over the seven first
# regrowths that followed them.
rd23 <- function(column, envs)
  mean(tapply(y14[[column]], list(y14$Env, y14$Entry), mean, na.rm = TRUE)[envs, "G7"])
annual_yield_irrigated    <- rd23("Yield", c("J4D1", "P4D1", "H4D1", "W5D1", "Y5D1", "L5D1", "D6D1"))
annual_survival_irrigated <- rd23("Regrowth", c("J4W2", "P5D2", "H5D2", "W6D2", "Y6D2", "L6D2", "D7D2")) / 100

# Link between first-crop yield and survival. Each environment is standardised, then
# averaged for each line.
line_average <- function(column, envs, change = identity) {
  x <- tapply(y12[[column]], list(y12$Entry, y12$Env), mean, na.rm = TRUE)[, envs]
  rowMeans(scale(change(x)), na.rm = TRUE)
}
r_yield_survival_irrigated <- link(
  line_average("Yield", c("J2D", "M2D", "S2D", "N2W")),
  line_average("Regrowth", c("J2W", "M2W", "J3D", "M3D", "S3D"),
               function(x) qnorm(pmin(pmax(x, 0.5), 99.5) / 100)))
# Laos and Yunnan together, weighted by the number of lines (12 and 21).
weights  <- c(12, 21) - 3
z        <- sum(weights * atanh(c(r_yield_survival[2], r_yield_survival_irrigated[2]))) / sum(weights)
r_pooled <- tanh(z + c(-1, 0, 1) * qnorm(0.975) / sqrt(sum(weights)))

# --- PR23 at Mengzhe: two harvests a year from one planting, t/ha ------------
pr23 <- rbind(first  = c(10.9, 8.7, 8.2, 8.1, 5.3),
              second = c(6.6, 6.4, 6.2, 6.0, 3.1))
pr23_rel <- colSums(pr23) / sum(pr23[, 1])

# --- Parameter table ---------------------------------------------------------
laos  <- "Laos trial data, doi 10.17632/7dr2kxzdyb.1"
china <- "Zhang et al. 2023, doi 10.1038/s41893-022-00997-3"
paper <- "Samson et al. 2018, doi 10.1017/S0014479717000266"
irri  <- "Seck et al. 2024, doi 10.3389/fpls.2024.1488814"
costs <- "Katiyar et al. 2025, doi 10.3389/fpls.2025.1681605"
yun12 <- "Yunnan trial data 2012-2013, doi 10.17632/n67tjb72yd.1"
yun14 <- "Yunnan trial data 2014-2017, doi 10.17632/fy9z5n4ycg.1"
eib   <- "CGIAR Excellence in Breeding, 2022 prices, https://excellenceinbreeding.org/node/178"

# est is one value, or c(low, value, high)
p <- function(parameter, est, unit, basis, source, confidence, note) {
  est <- unname(est)
  if (length(est) == 1) est <- c(NA, est, NA)
  data.frame(parameter, value = round(est[2], 3), low = round(est[1], 3),
             high = round(est[3], 3), unit, basis, source, confidence, note)
}

out <- rbind(
  p("n_chromosomes", 12, "count", "published", irri, "high", ""),
  p("chromosome_length", 1.2, "Morgan", "published", irri, "high", ""),
  p("yield_qtl_per_chromosome", 250, "count", "published", irri, "medium",
    "A modelling choice in that paper (3000 in total), not a measurement"),

  p("yield_first_crop_mean", mean(tapply(first$Yield, first$Env, mean)), "t/ha",
    "calculated", laos, "medium", "12 perennial lines, 3 sites, 2011; far below PR23 yields in China"),
  p("yield_first_crop_var_genotype", v_g, "(t/ha)^2", "calculated", laos, "medium",
    "12 lines already selected by breeders, so a new cross may vary more"),
  p("yield_first_crop_var_gxe", v_ge, "(t/ha)^2", "calculated", laos, "low",
    "Line by site; one year only"),
  p("yield_first_crop_var_error", v_e, "(t/ha)^2", "calculated", laos, "medium",
    "Per plot of 0.9 m2 harvested; larger plots should vary less"),
  p("yield_first_crop_var_genotype_irrigated", v_g_irrigated, "(t/ha)^2", "calculated", yun12, "medium",
    "21 lines, 3 sites in Yunnan, 2012; lines already selected by breeders"),
  p("yield_first_crop_var_gxe_irrigated", v_ge_irrigated, "(t/ha)^2", "calculated", yun12, "low",
    "Line by site; one season only"),
  p("yield_first_crop_var_error_irrigated", v_e_irrigated, "(t/ha)^2", "calculated", yun12, "medium",
    "Per plot, 2 replicates"),
  p("yield_first_crop_H2_plot", H2_plot, "ratio", "calculated", laos, "medium",
    "Broad sense, one plot at one site"),
  p("yield_first_crop_H2_trial_mean", H2_mean, "ratio", "calculated", laos, "medium",
    "Broad sense, mean of 3 sites x 3 replicates"),
  p("yield_H2_china", c(0.87, NA, 0.94), "ratio", "published", china, "medium",
    "Broad sense, published as a range; its trials include Laos, so not fully independent"),

  p("regrowth_yield_mean", mean(regrowth$Yield), "t/ha", "calculated", laos, "low",
    "Na Pok 2012 only, 10 lines, plots with data"),
  p("regrowth_yield_var_genotype", v_r, "(t/ha)^2", "calculated", laos, "low",
    "One site, so line-by-site variation is mixed in"),
  p("survival_mean", mean(survival), "%", "calculated", laos, "medium",
    "Plants that regrew after one dry season with irrigation, 12 lines"),
  p("survival_var_between_lines", v_s, "%^2", "calculated", laos, "low",
    "Includes measurement error, which the file does not allow us to separate"),
  p("survival_H2_china", c(0.88, NA, 0.96), "ratio", "published", china, "medium",
    "Broad sense regrowth rate, published as a range; same caution as yield_H2_china"),

  p("cor_first_yield_survival", r_yield_survival, "r", "calculated", laos, "low",
    "Averages of 12 lines, not a genetic correlation"),
  p("cor_first_yield_regrowth_yield", r_yield_regrowth, "r", "calculated", laos, "low",
    "Averages of 10 lines, not a genetic correlation"),
  p("cor_regrowth_yield_survival", r_regrow_survival, "r", "calculated", laos, "low",
    "Averages of 10 lines, not a genetic correlation"),
  p("cor_first_yield_survival_irrigated", r_yield_survival_irrigated, "r", "calculated", yun12, "low",
    "Averages of 21 lines, not a genetic correlation"),
  p("cor_first_yield_survival_pooled", r_pooled, "r", "calculated", paste0(laos, "; ", yun12), "low",
    "Laos and Yunnan together, weighted by the number of lines"),
  p("cor_genetic_yield_survival", c(-0.4, 0.1, 0.7), "r", "assumed", "none", "assumed",
    "Guided by cor_first_yield_survival_pooled; test the whole range in the simulation"),

  p("annual_yield_mean", annual_yield, "t/ha", "calculated", laos, "medium",
    "RD23, 3 sites, 2011; one annual variety"),
  p("annual_yield_mean_irrigated", annual_yield_irrigated, "t/ha", "calculated", yun14, "medium",
    "RD23, 7 first crops in Yunnan, 2014-2016; one annual variety"),
  p("annual_survival_irrigated", annual_survival_irrigated, "ratio", "calculated", yun14, "low",
    "RD23, first regrowth at 7 sites: 0.65 and 0.17 at two, 0 at five"),
  p("regrowth_ability_mean", mean(ability), "normal score", "calculated", laos, "medium",
    "Survival of 12 lines as qnorm(proportion)"),
  p("regrowth_ability_var", v_a, "normal score^2", "calculated", laos, "low",
    "Between lines; includes measurement error"),
  p("regrowth_kept_mean", kept_mean, "ratio", "calculated", laos, "low",
    "Regrown yield over first-crop yield, Na Pok 2012 over 2011, 10 lines; far below PR23 in China"),
  p("regrowth_kept_mean_poor_season", kept_mean_poor, "ratio", "calculated",
    paste0(laos, "; ", paper), "low",
    "Phonengam, published 2012 mean (0.17 t/ha) over 2011 yield in the file; used only by the poor-season growing site"),
  p("regrowth_kept_intercept", c(ci3[1, 1], coef(fit3)[1], ci3[1, 2]), "normal score",
    "calculated", laos, "low", "Fraction kept = pnorm(intercept + slope * regrowth ability)"),
  p("regrowth_kept_slope", c(ci3[2, 1], coef(fit3)[2], ci3[2, 2]), "normal score", "calculated",
    laos, "low", "As above; fitted to 10 line averages at one site"),
  # Both fitted by 05_validate.R, which stops if these values are out of date.
  p("regrowth_vigour_loss_irrigated", 0.15, "normal score", "calculated", china, "low",
    "Taken off the normal score at each regrowth after the first; fitted with the value below"),
  p("regrowth_kept_intercept_irrigated", 0.11, "normal score", "calculated", china, "low",
    "Fitted to PR23 at Mengzhe with the Laos slope; irrigated, two harvests a year"),

  do.call(rbind, lapply(2:5, function(y)
    p(paste0("pr23_yield_year", y, "_vs_year1"), pr23_rel[y], "ratio", "calculated",
      china, "medium", "One variety at Mengzhe; the irrigated setting is fitted to this trial"))),

  # Costs. They only put the breeding strategies on an equal footing.
  p("breeding_budget", c(26781, 31318, 39222), "US$", "published", costs, "medium",
    "Average cost of a rice breeding pipeline in India, Nepal, Tanzania and Ghana, without overheads"),
  p("cost_genotype", c(10, 10.5, 11), "US$ per plant", "published", eib, "medium",
    "Published as 10 to 11 for about 1000 markers"),
  p("cost_line", c(0.225, 0.251, NA), "US$ per line", "published", costs, "medium",
    "Selfing one line until it is fixed, by single seed descent"),
  p("cost_plot", c(5, 10, 20), "US$ per plot and harvest", "assumed", "none", "assumed",
    "No published value found for rice"),
  p("cost_cross", c(NA, 25, NA), "US$ per cross", "assumed", "none", "assumed",
    "Small beside the other costs"),
  p("markers_per_chromosome", 100, "count", "published", irri, "high",
    "1200 markers in total, like the 1k-RiCA rice panel")
)

write.csv(out, "parameters.csv", row.names = FALSE, na = "")
print(out[c("parameter", "value", "low", "high", "basis", "confidence")], row.names = FALSE)
