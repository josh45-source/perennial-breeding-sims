# Steps shared by the three breeding strategies: crossing, selfing, trials,
# genotyping and paying for them. Needs AlphaSimR, shared/ and settings.R.
#
# A programme `prog` holds the settings, the parents and the bill. Every step that
# costs money goes through pay(), and the programme stops if the budget is exceeded.

start_programme <- function(rice, s, b) {
  prog <- new.env()
  prog$s <- s; prog$b <- b; prog$rice <- rice; prog$SP <- rice$SP
  prog$bill <- c(crosses = 0, lines = 0, genotyping = 0, plots = 0)
  prog$generations <- 0
  prog$harvests <- 0                      # harvests waited for, one trial after another
  # Markers are places on the genome that are not genes.
  free <- setdiff(seq_len(s$n_chromosomes * s$sites_per_chromosome), rice$genes)
  chromosome <- (free - 1) %/% s$sites_per_chromosome
  prog$markers <- unlist(lapply(split(free, chromosome), function(x)
    sort(sample(x, b$markers_per_chromosome))), use.names = FALSE)
  prog
}

pay <- function(prog, item, amount) {
  prog$bill[item] <- prog$bill[item] + amount
  if (sum(prog$bill) > prog$b$budget + 1e-6) stop("Budget exceeded")
}

# Cost of taking one line through a trial.
trial_cost <- function(prog, harvests = prog$b$trial_harvests) {
  prog$s$reps * harvests * prog$b$cost_plot
}

# --- Crossing and selfing. Each call takes one generation. --------------------
cross_pairs <- function(prog, mothers, fathers, plan, progeny = 1) {
  pay(prog, "crosses", nrow(plan) * prog$b$cost_cross)
  prog$generations <- prog$generations + 1
  makeCross2(mothers, fathers, plan, nProgeny = progeny, simParam = prog$SP)
}

# Random pairs, never of a plant with itself. Each plant is used about equally often.
random_pairs <- function(n, n_pairs) {
  stopifnot(n > 1)
  first <- rep_len(sample.int(n), n_pairs)
  cbind(first, (first + sample.int(n - 1, n_pairs, replace = TRUE) - 1) %% n + 1)
}

self_plants <- function(prog, pop, progeny = 1, rounds = 1) {
  for (i in seq_len(rounds)) {
    pop <- self(pop, nProgeny = if (i == 1) progeny else 1, simParam = prog$SP)
    prog$generations <- prog$generations + 1
  }
  pop
}

# --- First step of every strategy: n lines from annual x perennial crosses. ---
first_lines <- function(prog, n) {
  s <- prog$s
  pay(prog, "crosses", s$n_crosses * prog$b$cost_cross)
  pay(prog, "lines", n * prog$b$cost_line)
  s$lines_per_cross <- ceiling(n / s$n_crosses)
  prog$generations <- prog$generations + 1 + s$selfing_rounds
  lines <- make_lines(prog$rice$annual, prog$rice$perennial, s, prog$SP)$lines
  lines[sort(sample.int(lines@nInd, n))]
}

# --- Field trial. Returns what a breeder would record for each line: ----------
#   total      yield added up over the harvests of the trial
#   first      yield of the first crop
#   regrowth   regrowth ability judged from the plants that survived each time
field_trial <- function(prog, pop, harvests = prog$b$trial_harvests) {
  pay(prog, "plots", pop@nInd * trial_cost(prog, harvests))
  prog$harvests <- prog$harvests + harvests
  s <- modifyList(prog$s, list(years = harvests, harvests_per_year = 1))
  g <- gv(pop)
  x <- follow_harvests(pop@id, g[, "yield"], g[, "regrowth"], s)
  recorded <- matrix(x$recorded, pop@nInd)
  out <- data.frame(total = rowSums(recorded), first = recorded[, 1])
  if (harvests > 1) {
    plants  <- matrix(x$stand, pop@nInd) * s$plants_per_rep * s$reps
    exposed <- rowSums(plants[, -harvests, drop = FALSE])
    alive   <- rowSums(plants[, -1, drop = FALSE])
    # Half a plant is added so that a line that all died or all lived has a value.
    out$regrowth <- qnorm((alive + 0.5) / (exposed + 1))
  }
  out
}

genotype <- function(prog, pop) {
  pay(prog, "genotyping", pop@nInd * prog$b$cost_genotype)
  look_up(prog, pop)
}
look_up <- function(prog, pop) pullSegSiteGeno(pop, simParam = prog$SP)[, prog$markers, drop = FALSE]

# Positions of the n highest values.
best <- function(x, n) order(x, decreasing = TRUE)[seq_len(min(n, length(x)))]

# Weights that turn first-crop yield and regrowth into one value per line. They are
# taken from the first trial, see choose_by in settings.R.
index_weights <- function(prog, trial) {
  traits <- c("first", "regrowth")
  switch(prog$b$choose_by,
         equal = 1 / sapply(trial[traits], sd),
         # how much each trait added to total yield in the trial
         total = coef(lm(total ~ first + regrowth, trial))[-1],
         stop('choose_by must be "equal" or "total"'))
}

# Value of each line in the first trial, from its own field records.
field_value <- function(prog, trial) {
  if (prog$b$choose_by == "total") return(trial$total)
  (as.matrix(trial[c("first", "regrowth")]) %*% index_weights(prog, trial))[, 1]
}

# --- Money for the first trial of strategies B and C, after everything else. --
lines_for_first_trial <- function(prog, other_costs) {
  b <- prog$b
  later <- 2 * b$candidates * b$cost_genotype + b$candidates * b$cost_line +
    b$final_lines * trial_cost(prog) + other_costs
  n <- floor((b$budget - prog$s$n_crosses * b$cost_cross - later) /
               (b$cost_line + trial_cost(prog) + b$cost_genotype))
  if (n < 50) stop("The budget leaves only ", n, " lines for the first trial")
  n
}

# --- Last step of strategies B and C: from genotyped plants to the final trial.
# predict() gives each plant a value from its markers.
finish_with_markers <- function(prog, candidates, predict, generations_left) {
  b <- prog$b
  chosen <- candidates[best(predict(genotype(prog, candidates)), b$selected)]
  lines  <- self_plants(prog, chosen, b$candidates / b$selected, generations_left)
  pay(prog, "lines", lines@nInd * b$cost_line)
  final  <- lines[best(predict(genotype(prog, lines)), b$final_lines)]
  list(lines = final, trial = field_trial(prog, final))
}

# --- True value of lines, known only inside the simulation. -------------------
# Yield added up over settings$years, without trial error or luck in plant survival.
true_value <- function(pop, s) {
  g <- gv(pop)
  s <- modifyList(s, list(reps = 1, plants_per_rep = 1e7))
  x <- follow_harvests(pop@id, g[, "yield"], g[, "regrowth"], s)
  last <- x$harvest == max(x$harvest)
  data.frame(total = rowSums(matrix(x$yield, pop@nInd)),
             first = pmax(g[, "yield"], 0), alive = x$stand[last])
}
