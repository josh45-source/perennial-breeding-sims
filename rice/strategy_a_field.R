# Strategy A: select on yield and regrowth in the field, with no backcross.
#
# Two rounds of the same thing: make lines, harvest them repeatedly from one
# planting, keep the best. No markers are used, so all the money goes into plots.
#
#   Years 1-3   annual x perennial crosses, selfed to lines
#   then        first trial
#   3 years     best lines crossed with each other, selfed to lines
#   then        final trial, where total yield decides

strategy_a <- function(prog) {
  b <- prog$b
  crosses <- (prog$s$n_crosses + b$n_crosses) * b$cost_cross
  n <- floor((b$budget - crosses) / (b$cost_line + trial_cost(prog)))
  n_first <- round(n * b$field_first_share)

  first   <- first_lines(prog, n_first)
  trial   <- field_trial(prog, first)
  parents <- first[best(field_value(prog, trial), b$n_parents)]

  n_second <- n - n_first
  f1    <- cross_pairs(prog, parents, parents, random_pairs(parents@nInd, b$n_crosses),
                       progeny = ceiling(n_second / b$n_crosses))
  lines <- self_plants(prog, f1, rounds = prog$s$selfing_rounds)
  lines <- lines[sort(sample.int(lines@nInd, n_second))]
  pay(prog, "lines", n_second * b$cost_line)
  c(list(first = first, first_trial = trial),
    list(lines = lines, trial = field_trial(prog, lines)))
}
