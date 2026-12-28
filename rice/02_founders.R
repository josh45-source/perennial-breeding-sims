# Virtual annual and perennial rice parents, and lines from crossing them.
# Needs AlphaSimR, shared/traits.R and a settings list (see settings.R).

# Cross pairs of parents, then self down to one line per F1 plant.
make_lines <- function(annual, perennial, s, SP) {
  plan <- cbind(rep_len(seq_len(annual@nInd), s$n_crosses),
                rep_len(seq_len(perennial@nInd), s$n_crosses))
  f1 <- makeCross2(annual, perennial, plan, nProgeny = s$lines_per_cross, simParam = SP)
  lines <- f1
  for (i in seq_len(s$selfing_rounds)) lines <- self(lines, simParam = SP)
  list(f1 = f1, lines = lines)
}

# Returns the simulation parameters, the positions of the genes, and four
# populations: annual, perennial, f1 and lines. Real annual x perennial F1 plants are partly sterile; that is
# not modelled.
make_rice <- function(s) {
  # Two groups of rice that separated some generations ago.
  n_each <- max(s$n_annual, s$n_perennial)
  haplotypes <- runMacs2(
    nInd = 2 * n_each, nChr = s$n_chromosomes, segSites = s$sites_per_chromosome,
    Ne = s$effective_size, bp = s$chromosome_bp, genLen = s$chromosome_morgans,
    mutRate = s$mutation_rate, split = s$split_generations)
  SP <- SimParam$new(haplotypes)
  SP$nThreads <- as.integer(s$threads)

  founders  <- newPop(haplotypes, simParam = SP)
  annual    <- makeDH(founders[seq_len(s$n_annual)], simParam = SP)
  perennial <- founders[n_each + seq_len(s$n_perennial)]
  reference <- make_lines(annual, perennial, s, SP)$lines

  # Choose the genes, then give them effects on both traits.
  genes <- as.vector(replicate(s$n_chromosomes, sort(sample.int(
    s$sites_per_chromosome, s$genes_per_chromosome)))) +
    rep((seq_len(s$n_chromosomes) - 1) * s$sites_per_chromosome, each = s$genes_per_chromosome)
  dosage <- function(pop) pullSegSiteGeno(pop, simParam = SP)[, genes, drop = FALSE]
  made <- make_effects(
    dosage(reference), dosage(annual), dosage(perennial),
    annual_mean    = c(s$annual_yield, qnorm(s$annual_survival)),
    perennial_mean = c(s$perennial_yield, qnorm(s$perennial_survival)),
    variance       = c(s$yield_variance, s$regrowth_variance),
    correlation    = s$cor_yield_regrowth)
  add_traits(SP, made)

  annual    <- resetPop(annual, simParam = SP)
  perennial <- resetPop(perennial, simParam = SP)
  c(list(SP = SP, genes = genes, annual = annual, perennial = perennial),
    make_lines(annual, perennial, s, SP))
}
