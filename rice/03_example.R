# Example run: cross annual and perennial rice, then follow the parents and the
# new lines through repeated harvests from one planting.
#
# Run from the rice/ folder:  Rscript 03_example.R
# Writes results/example_harvests.csv, example_correlations.csv and example.png.
# For another growing_site in settings.R, its name is added to the file names.
# Needs AlphaSimR. No breeding strategy is compared here.

suppressPackageStartupMessages(library(AlphaSimR))
source("../shared/perennial.R")
source("../shared/traits.R")
source("settings.R")
source("02_founders.R")

correlations <- c(-0.4, 0.1, 0.7)   # the values to compare
runs         <- 10                  # repeats of the whole simulation for each value

one_run <- function(run, correlation) {
  s <- settings
  s$cor_yield_regrowth <- correlation
  set.seed(s$seed + run)            # the same founders for every correlation
  rice <- make_rice(s)

  follow <- function(pop, group) {
    g <- gv(pop)
    cbind(group = group, follow_harvests(pop@id, g[, "yield"], g[, "regrowth"], s))
  }
  lines <- follow(rice$lines, "New lines")
  total <- tapply(lines$recorded, lines$id, sum)
  best  <- names(sort(total, decreasing = TRUE))[seq_len(ceiling(length(total) / 10))]
  all <- rbind(follow(rice$annual, "Annual parents"),
               follow(rice$perennial, "Perennial parents"),
               lines,
               transform(lines[lines$id %in% best, ], group = "Best tenth of new lines"))

  means <- aggregate(cbind(yield, stand) ~ harvest + group, all, mean)
  g     <- gv(rice$lines)
  last  <- lines[lines$harvest == max(lines$harvest), ]
  list(means = cbind(correlation, run, means),
       links = data.frame(correlation, run,
                          cor_in_new_lines  = cor(g[, "yield"], g[, "regrowth"]),
                          lines_half_alive  = mean(last$stand >= 0.5),
                          best_total_yield  = sum(means$yield[means$group == "Best tenth of new lines"])))
}

results <- list()
for (r in correlations) for (i in seq_len(runs)) results[[length(results) + 1]] <- one_run(i, r)

# Average over runs, with the standard deviation between runs.
summarise <- function(formula, data) {
  out <- do.call(data.frame, aggregate(formula, data, function(x) c(mean = mean(x), sd = sd(x))))
  names(out) <- sub("\\.(mean|sd)$", "_\\1", names(out))
  number <- sapply(out, is.numeric)
  out[number] <- lapply(out[number], round, 3)
  out
}
groups   <- c("Annual parents", "Perennial parents", "New lines", "Best tenth of new lines")
harvests <- summarise(cbind(yield, stand) ~ harvest + group + correlation,
                      do.call(rbind, lapply(results, `[[`, "means")))
harvests <- harvests[order(harvests$correlation, match(harvests$group, groups), harvests$harvest), ]
links    <- summarise(cbind(cor_in_new_lines, lines_half_alive, best_total_yield) ~ correlation,
                      do.call(rbind, lapply(results, `[[`, "links")))

prefix <- paste0("results/example", if (growing_site != "laos") paste0("_", growing_site))
dir.create("results", showWarnings = FALSE)
write.csv(harvests, paste0(prefix, "_harvests.csv"), row.names = FALSE)
write.csv(links, paste0(prefix, "_correlations.csv"), row.names = FALSE)
print(links, row.names = FALSE)

# --- Figure, for the correlation in settings.R -------------------------------
shown <- harvests[harvests$correlation == settings$cor_yield_regrowth, ]
if (nrow(shown) > 0) {
  colours <- c("#257de0", "#f47230", "#00b894", "#f2a600")
  symbols <- c(16, 17, 15, 18)
  panel <- function(column, title, top) {
    plot(NA, xlim = range(shown$harvest), ylim = c(0, top), axes = FALSE, xlab = "Harvest",
         ylab = "", main = title, adj = 0, font.main = 1, col.lab = "#666666", col.main = "#191919")
    grid(nx = NA, ny = NULL, col = "#e6e6e6", lty = 1)
    axis(1, at = unique(shown$harvest), lwd = 0, col.axis = "#666666")
    axis(2, lwd = 0, las = 1, col.axis = "#666666")
    for (k in seq_along(groups)) {
      d <- shown[shown$group == groups[k], ]
      lines(d$harvest, d[[column]], type = "o", col = colours[k], pch = symbols[k], lwd = 2, cex = 1.3)
    }
  }
  png(paste0(prefix, ".png"), width = 2000, height = 1050, res = 200)
  layout(rbind(1:2, 3), heights = c(6, 1))
  par(mar = c(4, 3.5, 3, 1), family = "sans")
  panel("yield_mean", "Grain yield, t/ha", max(3, shown$yield_mean))
  panel("stand_mean", "Share of plants alive", 1)
  par(mar = c(0, 0, 0, 0))
  plot.new()
  legend("center", groups, col = colours, pch = symbols, lwd = 2, pt.cex = 1.3,
         horiz = TRUE, bty = "n", text.col = "#191919")
  invisible(dev.off())
}
