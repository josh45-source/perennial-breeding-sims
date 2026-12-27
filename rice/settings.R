# Settings for the perennial rice simulation. This is the file to edit.
#
# Values read with from_table() come from parameters.csv, which gives the
# source and confidence of each one. To try another value, replace the call
# with a number. Values marked "assumed" have no data behind them yet.

parameters <- read.csv("parameters.csv")
from_table <- function(name) {
  value <- parameters$value[parameters$parameter == name]
  if (length(value) != 1 || is.na(value)) stop("No single value for ", name, " in parameters.csv")
  value
}

settings <- list(
  seed = 2026,

  # --- The question to explore ---
  # Correlation between the effects of the same genes on first-crop yield and on
  # regrowth ability. Assumed; test the whole range from -0.4 to 0.7.
  cor_yield_regrowth = from_table("cor_genetic_yield_survival"),

  # --- Harvests ---
  years             = 5,
  harvests_per_year = 1,      # Laos had one a year; irrigated sites in China had two

  # --- Parents and crosses ---
  n_annual          = 20,     # assumed; annual parents are fully inbred
  n_perennial       = 20,     # assumed; perennial parents are not inbred
  n_crosses         = 20,     # assumed; annual x perennial
  lines_per_cross   = 10,     # assumed
  selfing_rounds    = 5,      # assumed; from F1 to F6, one plant kept each round

  # --- Parent averages ---
  annual_yield       = from_table("annual_yield_mean"),   # t/ha
  perennial_yield    = 0.5,   # t/ha, assumed: wild parents give little grain
  annual_survival    = 0.005, # assumed: near zero, as no RD23 plant regrew in Laos
  perennial_survival = 0.98,  # assumed: wild parents almost always regrow

  # --- Genetic variation, apart from the difference between the parents ---
  yield_variance    = from_table("yield_first_crop_var_genotype"),
  regrowth_variance = from_table("regrowth_ability_var"),

  # --- Regrowth ---
  # Fraction of first-crop yield kept = pnorm(intercept + slope * ability).
  # From one dry Laos site; PR23 in China kept much more. Low confidence.
  kept_intercept = from_table("regrowth_kept_intercept"),
  kept_slope     = from_table("regrowth_kept_slope"),
  ageing         = 0,         # assumed; ability lost at each regrowth after the first
  # Surviving plants fill the gaps until this share of the plants is left. Based
  # on Zhang et al. 2023: yield held while the regrowth rate stayed above 75%.
  full_yield_stand = 0.75,

  # --- Field trial ---
  reps           = 3,
  plants_per_rep = 100,       # assumed
  gxe_variance   = from_table("yield_first_crop_var_gxe"),
  error_variance = from_table("yield_first_crop_var_error"),

  # --- Genome ---
  n_chromosomes      = from_table("n_chromosomes"),
  chromosome_morgans = from_table("chromosome_length"),
  chromosome_bp      = 3e7,    # Seck et al. 2024
  mutation_rate      = 2.5e-8, # Seck et al. 2024
  effective_size     = 60,     # Seck et al. 2024, for non-elite rice
  genes_per_chromosome = from_table("yield_qtl_per_chromosome"),
  sites_per_chromosome = 500,  # assumed; leaves sites free for markers later
  split_generations    = 1000, # assumed; time since the two groups separated

  threads = 2
)
