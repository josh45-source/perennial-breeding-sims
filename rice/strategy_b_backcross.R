# Strategy B: backcross to annual rice, using markers to keep regrowth.
#
# The best lines of the first trial are crossed back to the best annual parents, to
# recover yield. Regrowth would be lost on the way, so plants are chosen by markers
# whose effects on regrowth were estimated in the first trial.
#
#   Years 1-3   annual x perennial crosses, selfed to lines
#   then        first trial, with every line genotyped
#   3 years     best lines x annual parents; plants chosen by markers for regrowth
#               in the first segregating generation and again as finished lines
#   then        final trial, where total yield decides

strategy_b <- function(prog) {
  b <- prog$b
  stopifnot(b$backcrosses %in% 1:2)
  annual <- prog$rice$annual
  n_first <- lines_for_first_trial(prog, b$backcrosses * b$n_crosses * b$cost_cross +
                                     annual@nInd * trial_cost(prog, harvests = 1))

  first   <- first_lines(prog, n_first)
  trial   <- field_trial(prog, first)
  fit     <- fit_markers(genotype(prog, first), trial$regrowth)
  parents <- first[best(field_value(prog, trial), b$n_parents)]

  # Annual parents are compared beside the first trial, so this takes no extra time.
  waited <- prog$harvests
  annual <- annual[best(field_trial(prog, annual, harvests = 1)$first, b$n_annual_parents)]
  prog$harvests <- waited

  pairs <- function(n) cbind(rep_len(seq_len(n), b$n_crosses),
                             sample(rep_len(seq_len(annual@nInd), b$n_crosses)))
  per_cross <- b$candidates / b$n_crosses
  f1 <- cross_pairs(prog, parents, annual, pairs(parents@nInd))
  candidates <- if (b$backcrosses == 1) self_plants(prog, f1, per_cross) else
    cross_pairs(prog, f1, annual, pairs(f1@nInd), per_cross)

  c(list(first = first, first_trial = trial),
    finish_with_markers(prog, candidates, function(m) predict_markers(fit, m),
                        generations_left = prog$s$selfing_rounds - 1))
}
