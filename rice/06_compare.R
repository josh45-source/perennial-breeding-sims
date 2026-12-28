# Compare three rice breeding strategies on the same budget and in the same time.
#
# Run from the rice/ folder:  Rscript 06_compare.R
# For a quick try with 4 repeats:  Rscript 06_compare.R 4
# Writes results/compare.csv, compare_differences.csv, compare_checks.csv and compare.png
# Needs AlphaSimR. Budget, costs and population sizes are in settings.R.
#
# Within a repeat, all strategies start from the same parents. Differences between
# strategies are therefore calculated repeat by repeat.

runs <- as.integer(c(commandArgs(trailingOnly = TRUE), 100)[1])   # repeats
correlations  <- c(-0.4, 0.1, 0.7)               # links between yield and regrowth
growing_sites <- c("laos", "irrigated", "poor")  # see settings.R
cores         <- max(1, min(8, parallel::detectCores() - 1), na.rm = TRUE)

# Would other assumptions change the answer? Each check changes some of the
# `breeding` settings and is run at the growing site chosen in settings.R.
checks <- list(
  "Choose by total yield"               = list(choose_by = "total"),
  "Cheap plots (US$ 5)"                 = list(cost_plot = 5),
  "Costly plots (US$ 20)"               = list(cost_plot = 20, candidates = 200, final_lines = 25),
  "A: 30% of plots in first trial"      = list(field_first_share = 0.3),
  "A: 70% of plots in first trial"      = list(field_first_share = 0.7),
  "B: two backcrosses"                  = list(backcrosses = 2),
  "B and C: half the genotyped plants"  = list(candidates = 160),
  "B and C: 100 lines in final trial"   = list(final_lines = 100)
)

load_all <- function() {
  suppressPackageStartupMessages(library(AlphaSimR))
  for (f in c("../shared/perennial.R", "../shared/traits.R", "../shared/genomic.R", "settings.R",
              "02_founders.R", "breeding_steps.R", "strategy_a_field.R",
              "strategy_b_backcross.R", "strategy_c_genomic.R")) source(f)
}

# One repeat for one correlation. Every growing site starts from the same genomes, but
# the genes get the yields and annual survival of that site. All checks use the same
# parents. The result does not depend on the number of cores.
one_repeat <- function(job, cases) {
  at <- sapply(cases, `[[`, "site")
  do.call(rbind, lapply(unique(at), function(site) {
    s <- modifyList(settings, sites[[site]])
    s$threads            <- 1
    s$cor_yield_regrowth <- job$correlation
    set.seed(s$seed + job$run)
    rice <- make_rice(s)
    do.call(rbind, lapply(cases[at == site], function(case) one_case(c(job, case), rice, s)))
  }))
}

# All strategies for one growing site and one set of `breeding` settings.
one_case <- function(job, rice, s) {
  strategies <- list(A = strategy_a, B = strategy_b, C = strategy_c)
  b <- modifyList(breeding, job$changes)

  set.seed(s$seed + job$run)
  start <- true_value(rice$lines, s)    # lines from the first crosses, not selected
  describe <- function(strategy, value, ...) data.frame(
    site = job$site, check = job$check, correlation = job$correlation, run = job$run,
    strategy, total = mean(value$total), gain = mean(value$total) - mean(start$total),
    first_crop = mean(value$first), alive = mean(value$alive), ...)

  rows <- lapply(names(strategies), function(k) {
    set.seed(s$seed + 1000 * match(k, names(strategies)) + job$run)
    prog   <- start_programme(rice, s, b)
    done   <- strategies[[k]](prog)
    chosen <- done$lines[best(done$trial$total, b$n_released)]
    diversity <- function(pop) gene_diversity(look_up(prog, pop))
    describe(k, true_value(chosen, s),
             diversity_kept = diversity(done$lines) / diversity(done$first),
             lines_first_trial = done$first@nInd, lines_final_trial = done$lines@nInd,
             years = prog$generations / b$generations_per_year +
               prog$harvests / s$harvests_per_year,
             cost = sum(prog$bill), t(prog$bill))
  })
  # For comparison: the parents and the lines before any selection.
  none <- data.frame(diversity_kept = NA, lines_first_trial = NA, lines_final_trial = NA, years = NA,
                     cost = NA, crosses = NA, lines = NA, genotyping = NA, plots = NA)
  annual <- true_value(rice$annual, s)
  do.call(rbind, c(rows, list(describe("Unselected lines", start, none),
                              describe("Annual parents, planted once", annual, none))))
}

load_all()
cases <- c(lapply(growing_sites, function(x) list(site = x, check = "none", changes = list())),
           unname(Map(function(name, x) list(site = growing_site, check = name, changes = x),
                      names(checks), checks)))
jobs  <- expand.grid(correlation = correlations, run = seq_len(runs))
jobs  <- lapply(seq_len(nrow(jobs)), function(i) as.list(jobs[i, ]))
cat(length(jobs), "sets of parents,", length(cases), "cases for each, on", cores, "cores\n")
# One thread per core, or the matrix libraries of some R versions compete for cores.
Sys.setenv(OPENBLAS_NUM_THREADS = 1, OMP_NUM_THREADS = 1)
cluster <- parallel::makeCluster(cores)
parallel::clusterExport(cluster, c("load_all", "one_case"))
invisible(parallel::clusterEvalQ(cluster, load_all()))
results <- do.call(rbind, parallel::parLapplyLB(cluster, jobs, one_repeat, cases, chunk.size = 1))
parallel::stopCluster(cluster)

# --- Tables -------------------------------------------------------------------
round_all <- function(x) { n <- sapply(x, is.numeric); x[n] <- lapply(x[n], round, 3); x }
by_group  <- function(x, columns) split(x, x[columns], drop = TRUE, lex.order = TRUE)
labels    <- c("site", "check", "correlation")

# Averages over repeats. total_low and total_high are a 95% confidence interval.
half_width <- function(x) qt(0.975, length(x) - 1) * sd(x) / sqrt(length(x))
averages <- do.call(rbind, unname(lapply(by_group(results, c(labels, "strategy")), function(d) {
  numbers <- setdiff(names(d), c(labels, "strategy", "run"))
  cbind(d[1, c(labels, "strategy")], runs = nrow(d), t(colMeans(d[numbers])),
        total_low = mean(d$total) - half_width(d$total), total_high = mean(d$total) + half_width(d$total))
})))

# Differences in yield between strategies, with a 95% confidence interval for the
# average and the share of repeats in which the first one was better.
compare_two <- function(d, one, two) {
  x <- d$total[d$strategy == one] - d$total[d$strategy == two]
  stopifnot(d$run[d$strategy == one] == d$run[d$strategy == two])
  cbind(d[1, labels], comparison = paste(one, "minus", two), difference = mean(x),
        low = mean(x) - half_width(x), high = mean(x) + half_width(x), share_better = mean(x > 0))
}
differences <- do.call(rbind, unname(lapply(by_group(results, labels), function(d)
  rbind(compare_two(d, "B", "A"), compare_two(d, "C", "A"), compare_two(d, "C", "B")))))

order_rows <- function(x) x[order(match(x$site, growing_sites), match(x$check, c("none", names(checks))),
                                  x$correlation), ]
averages    <- order_rows(averages)
differences <- order_rows(differences)
main  <- averages$check == "none"
dir.create("results", showWarnings = FALSE)
save <- function(x, file) write.csv(round_all(x), file.path("results", file), row.names = FALSE, na = "")
save(averages[main, names(averages) != "check"], "compare.csv")
save(differences[differences$check == "none", names(differences) != "check"], "compare_differences.csv")
save(differences[differences$check != "none", ], "compare_checks.csv")
print(round_all(averages[main, c("site", "correlation", "strategy", "total", "gain", "first_crop",
                                 "alive", "diversity_kept", "cost", "years")]), row.names = FALSE)
print(round_all(differences), row.names = FALSE)

# --- Figure -------------------------------------------------------------------
shown   <- averages[main, ]
titles  <- c(laos = "Laos, 5 harvests", irrigated = "Irrigated, 10 harvests",
             poor = "Poor regrowth every year, 5 harvests")
names_shown <- c(A = "A: field selection", B = "B: backcross with markers", C = "C: genomic selection")
colours <- c(A = "#257de0", B = "#f47230", C = "#00b894")
symbols <- c(A = 16, B = 17, C = 15)
png("results/compare.png", width = 2200, height = 1050, res = 200)
layout(rbind(1:3, 4), heights = c(6, 1))
par(mar = c(4, 3.5, 3, 1), family = "sans")
for (site in growing_sites) {
  d <- shown[shown$site == site, ]
  plot(NA, xlim = c(0.8, length(correlations) + 0.2), ylim = c(0, max(d$total_high, na.rm = TRUE) * 1.05), axes = FALSE,
       xlab = "Correlation between yield and regrowth", ylab = "", main = titles[[site]],
       adj = 0, font.main = 1, col.lab = "#666666", col.main = "#191919")
  grid(nx = NA, ny = NULL, col = "#e6e6e6", lty = 1)
  axis(1, at = seq_along(correlations), labels = correlations, lwd = 0, col.axis = "#666666")
  axis(2, lwd = 0, las = 1, col.axis = "#666666")
  abline(h = d$total[d$strategy == "Annual parents, planted once"][1], col = "#666666", lty = 2, lwd = 1.5)
  for (k in names(names_shown)) {
    x <- d[d$strategy == k, ]
    at <- match(x$correlation, correlations)
    segments(at, x$total_low, at, x$total_high, col = colours[[k]], lwd = 2)
    lines(at, x$total, type = "o", col = colours[[k]], pch = symbols[[k]], lwd = 2, cex = 1.3)
  }
}
par(mar = c(0, 0, 0, 0))
plot.new()
legend("center", c(names_shown, "Annual parents, planted once"), col = c(colours, "#666666"),
       pch = c(symbols, NA), lty = c(1, 1, 1, 2), lwd = 2, pt.cex = 1.3, horiz = TRUE, bty = "n",
       text.col = "#191919")
invisible(dev.off())
