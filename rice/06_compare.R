# Compare three rice breeding strategies on the same budget and in the same time.
#
# Run from the rice/ folder:  Rscript 06_compare.R
# For a quick try with 4 repeats:  Rscript 06_compare.R 4
# A second number sets how many cores to use:  Rscript 06_compare.R 100 2
# Writes results/compare.csv, compare_differences.csv, compare.png and
# compare_large_genes.png
# Needs AlphaSimR. Resources, costs and population sizes are in settings.R.
#
# Within a repeat, all strategies start from the same parents. Differences between
# strategies are therefore calculated repeat by repeat.

options       <- as.integer(commandArgs(trailingOnly = TRUE))
runs          <- c(options[1], 100)[1 + is.na(options[1])]   # repeats
correlations  <- c(-0.4, 0.1, 0.7)               # links between yield and regrowth
growing_sites <- c("laos", "irrigated", "poor")  # see settings.R
rules         <- c("equal", "total")             # how lines are chosen: choose_by in settings.R
large_genes   <- c(0, 2, 5)                      # large regrowth genes; 0 means many small ones
cores         <- if (length(options) > 1) options[2] else
  max(1, min(8, parallel::detectCores() - 1), na.rm = TRUE)

load_all <- function() {
  suppressPackageStartupMessages(library(AlphaSimR))
  for (f in c("../shared/perennial.R", "../shared/traits.R", "../shared/genomic.R", "settings.R",
              "02_founders.R", "breeding_steps.R", "strategy_a_field.R",
              "strategy_b_backcross.R", "strategy_c_genomic.R")) source(f)
}

# One repeat. Every case starts from the same genomes. The genes then get the yields and
# annual survival of the growing site, the correlation and the number of large genes.
# The result does not depend on the number of cores.
one_repeat <- function(run, correlations, cases) {
  set.seed(settings$seed + run)
  settings$threads <- 1
  genomes <- make_genomes(settings)
  after   <- .Random.seed
  results <- list()
  # Cases that differ only in the trials or the strategies share their parents.
  founders <- sapply(cases, function(case) paste(case$site, case$large_genes, case$annual_survival))
  for (correlation in correlations) for (same in split(cases, founders)) {
    s <- modifyList(settings, sites[[same[[1]]$site]])
    s$cor_yield_regrowth   <- correlation
    s$large_regrowth_genes <- same[[1]]$large_genes
    if (!is.na(same[[1]]$annual_survival)) s$annual_survival <- same[[1]]$annual_survival
    assign(".Random.seed", after, envir = globalenv())
    rice <- make_rice(s, genomes)
    results <- c(results, lapply(same, function(case)
      one_case(c(list(run = run, correlation = correlation), case), rice, s)))
  }
  do.call(rbind, results)
}

# All strategies for one growing site and one set of `breeding` settings.
one_case <- function(job, rice, s) {
  strategies <- list(A = strategy_a, B = strategy_b, C = strategy_c)
  b <- modifyList(breeding, c(job$changes, choose_by = job$rule))

  set.seed(s$seed + job$run)
  start <- true_value(rice$lines, s)    # lines from the first crosses, not selected
  describe <- function(strategy, value, ...) data.frame(
    site = job$site, rule = job$rule, large_genes = job$large_genes,
    check = job$check, correlation = job$correlation, run = job$run,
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
             # What the resources were spent on, and the share of them that was used.
             plots_harvested = prog$bill[["plots"]] / b$cost_plot,
             plants_genotyped = prog$bill[["genotyping"]] / b$cost_genotype,
             resources_used = sum(prog$bill) / b$budget)
  })
  # For comparison: the parents and the lines before any selection.
  none <- data.frame(diversity_kept = NA, lines_first_trial = NA, lines_final_trial = NA, years = NA,
                     plots_harvested = NA, plants_genotyped = NA, resources_used = NA)
  annual <- true_value(rice$annual, s)
  do.call(rbind, c(rows, list(describe("Unselected lines", start, none),
                              describe("Annual parents, planted once", annual, none))))
}

load_all()
# Would other assumptions change the answer? Each check changes some of the
# `breeding` settings and is run in Laos.
checks <- list(
  "Plots at half the cost"              = list(cost_plot = breeding$cost_plot / 2),
  "Plots at double the cost"            = list(cost_plot = breeding$cost_plot * 2, candidates = 200,
                                               final_lines = 25),
  "A: 30% of plots in first trial"      = list(field_first_share = 0.3),
  "A: 70% of plots in first trial"      = list(field_first_share = 0.7),
  "B and C: half the genotyped plants"  = list(candidates = 160),
  "B and C: 100 lines in final trial"   = list(final_lines = 100)
)

# annual_survival replaces the value of the growing site, unless it is NA.
add_cases <- function(site, rule, large_genes, check = "none", changes = list(), annual_survival = NA) {
  grid <- expand.grid(site = site, rule = rule, large_genes = large_genes, stringsAsFactors = FALSE)
  lapply(seq_len(nrow(grid)), function(i) c(as.list(grid[i, ]), list(check = check, changes = changes,
                                                              annual_survival = annual_survival)))
}
cases <- c(add_cases(growing_sites, rules, large_genes),
           add_cases("laos", "equal", large_genes, "B: two backcrosses", list(backcrosses = 2)),
           # The irrigated value, 12%, is an average of sites where most had none.
           add_cases("irrigated", rules, c(0, 2), "Annual rice almost never regrows",
                     annual_survival = sites$laos$annual_survival),
           do.call(c, unname(Map(function(name, x) add_cases("laos", "equal", 0, name, x),
                                 names(checks), checks))))
cat(runs, "repeats of", length(cases) * length(correlations), "cases on", cores, "cores\n")
# One thread per core, or the matrix libraries of some R versions compete for cores.
Sys.setenv(OPENBLAS_NUM_THREADS = 1, OMP_NUM_THREADS = 1)
cluster <- parallel::makeCluster(cores)
parallel::clusterExport(cluster, c("load_all", "one_case"))
invisible(parallel::clusterEvalQ(cluster, load_all()))
results <- do.call(rbind, parallel::parLapplyLB(cluster, seq_len(runs), one_repeat, correlations,
                                                     cases, chunk.size = 1))
parallel::stopCluster(cluster)

# --- Tables -------------------------------------------------------------------
round_all <- function(x) { n <- sapply(x, is.numeric); x[n] <- lapply(x[n], round, 3); x }
by_group  <- function(x, columns) split(x, x[columns], drop = TRUE, lex.order = TRUE)
labels    <- c("site", "rule", "large_genes", "check", "correlation")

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

order_rows <- function(x) x[order(x$large_genes, match(x$rule, rules), match(x$site, growing_sites),
                                  match(x$check, unique(sapply(cases, `[[`, "check"))), x$correlation), ]
averages    <- order_rows(averages)
differences <- order_rows(differences)
dir.create("results", showWarnings = FALSE)
save <- function(x, file) write.csv(round_all(x), file.path("results", file), row.names = FALSE, na = "")
save(averages, "compare.csv")
save(differences, "compare_differences.csv")
print(round_all(differences), row.names = FALSE)

# --- Figures ------------------------------------------------------------------
site_titles <- c(laos = "Laos, 5 harvests", irrigated = "Irrigated, 10 harvests",
                 poor = "Poor regrowth every year, 5 harvests")
names_shown <- c(A = "A: field selection", B = "B: backcross with markers", C = "C: genomic selection")
colours <- c(A = "#257de0", B = "#f47230", C = "#00b894")
symbols <- c(A = 16, B = 17, C = 15)

# One column for each growing site, and one row for each table in `rows`. The names of
# `rows` are the second line of the titles. A site has the same scale in every row.
draw <- function(file, rows) {
  png(file.path("results", file), width = 2200, height = 100 + 900 * length(rows), res = 200)
  panels <- matrix(seq_len(3 * length(rows)), ncol = 3, byrow = TRUE)
  layout(rbind(panels, max(panels) + 1), heights = c(rep(6, length(rows)), 0.8))
  par(mar = c(4.5, 3.5, 4, 1), family = "sans")
  for (row in names(rows)) for (site in growing_sites) {
    all <- do.call(rbind, rows)
    d   <- rows[[row]][rows[[row]]$site == site, ]
    plot(NA, xlim = c(0.8, length(correlations) + 0.2), axes = FALSE,
         ylim = c(0, max(all$total_high[all$site == site]) * 1.05),
         xlab = "Correlation between yield and regrowth", ylab = "",
         main = paste0(site_titles[[site]], "\n", row),
         adj = 0, font.main = 1, col.lab = "#666666", col.main = "#191919")
    grid(nx = NA, ny = NULL, col = "#e6e6e6", lty = 1)
    axis(1, at = seq_along(correlations), labels = correlations, lwd = 0, col.axis = "#666666")
    axis(2, lwd = 0, las = 1, col.axis = "#666666")
    abline(h = d$total[d$strategy == "Annual parents, planted once"][1], col = "#666666", lty = 2, lwd = 1.5)
    for (k in names(names_shown)) {
      x  <- d[d$strategy == k, ]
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
}
pick <- function(rule, large_genes) averages[averages$check == "none" & averages$rule == rule &
                                               averages$large_genes == large_genes, ]
draw("compare.png", list("Lines chosen by yield and regrowth equally" = pick("equal", 0),
                         "Lines chosen by total yield" = pick("total", 0)))
draw("compare_large_genes.png", list("Many small genes for regrowth" = pick("equal", 0),
                                     "Two large genes for regrowth" = pick("equal", 2)))
