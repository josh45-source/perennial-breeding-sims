# Strategy C: genomic selection on yield and regrowth together.
#
# The first trial is used to estimate marker effects on first-crop yield and on
# regrowth. Later plants are chosen by both together. There is no backcross.
#
#   Years 1-3   annual x perennial crosses, selfed to lines
#   then        first trial, with every line genotyped
#   3 years     best lines crossed, then crossed again; plants chosen by markers in
#               the second cross and again as finished lines
#   then        final trial, where total yield decides

strategy_c <- function(prog) {
  b <- prog$b
  n_first <- lines_for_first_trial(prog, 2 * b$n_crosses * b$cost_cross)

  first   <- first_lines(prog, n_first)
  trial   <- field_trial(prog, first)
  markers <- genotype(prog, first)
  fits    <- lapply(trial[c("first", "regrowth")], function(y) fit_markers(markers, y))
  weights <- index_weights(prog, trial)
  predict_index <- function(m)
    (sapply(fits, predict_markers, markers = m) %*% weights)[, 1]

  parents <- first[best(predict_index(markers), b$n_parents)]
  f1 <- cross_pairs(prog, parents, parents, random_pairs(parents@nInd, b$n_crosses))
  candidates <- cross_pairs(prog, f1, f1, random_pairs(f1@nInd, b$n_crosses),
                            b$candidates / b$n_crosses)

  c(list(first = first, first_trial = trial),
    finish_with_markers(prog, candidates, predict_index,
                        generations_left = prog$s$selfing_rounds - 1))
}
