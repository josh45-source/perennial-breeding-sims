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

# Where the crop grows. This sets the number of harvests a year, the yield kept by
# regrown crops and how fast it falls with age, the first-crop yields, and how often
# annual rice regrows:
#   "laos"       dry Laos site, one harvest a year
#   "irrigated"  irrigated land as in Yunnan, China, two harvests a year. The yield
#                kept and the loss of vigour are fitted to PR23 at one site (see
#                05_validate.R), so PR23 can no longer confirm them. First-crop yields
#                and annual rice come from other trials in Yunnan.
#   "poor"       as "laos", but regrown crops keep only the 6.6% seen at Phonengam in
#                2012, in every year. A worst case, not a forecast.
# How well perennial lines survive comes from Laos in all cases.
growing_site <- "laos"

# Each value below replaces the setting of the same name further down.
sites <- list(
  laos = list(
    harvests_per_year = 1,
    kept_intercept    = from_table("regrowth_kept_intercept"),
    vigour_loss       = 0,      # not known: Laos had only one regrown crop
    annual_yield      = from_table("annual_yield_mean"),
    annual_survival   = 0.005,  # assumed: near zero, as no RD23 plant regrew in Laos
    yield_variance    = from_table("yield_first_crop_var_genotype"),
    gxe_variance      = from_table("yield_first_crop_var_gxe"),
    error_variance    = from_table("yield_first_crop_var_error")),
  irrigated = list(
    harvests_per_year = 2,
    kept_intercept    = from_table("regrowth_kept_intercept_irrigated"),
    vigour_loss       = from_table("regrowth_vigour_loss_irrigated"),
    annual_yield      = from_table("annual_yield_mean_irrigated"),
    annual_survival   = from_table("annual_survival_irrigated"),
    yield_variance    = from_table("yield_first_crop_var_genotype_irrigated"),
    gxe_variance      = from_table("yield_first_crop_var_gxe_irrigated"),
    error_variance    = from_table("yield_first_crop_var_error_irrigated"))
)
sites$poor <- modifyList(sites$laos, list(
  # so that a line of average regrowth ability in Laos keeps 6.6%
  kept_intercept = qnorm(from_table("regrowth_kept_mean_poor_season")) -
    from_table("regrowth_kept_slope") * from_table("regrowth_ability_mean")))
if (!growing_site %in% names(sites)) stop("growing_site must be one of: ", toString(names(sites)))

settings <- list(
  seed = 2026,

  # --- The question to explore ---
  # Correlation between the effects of the same genes on first-crop yield and on
  # regrowth ability. Assumed; test the whole range from -0.4 to 0.7.
  cor_yield_regrowth = from_table("cor_genetic_yield_survival"),

  # --- Harvests ---
  years             = 5,
  harvests_per_year = sites[[growing_site]]$harvests_per_year,

  # --- Parents and crosses ---
  n_annual          = 20,     # assumed; annual parents are fully inbred
  n_perennial       = 20,     # assumed; perennial parents are not inbred
  n_crosses         = 20,     # assumed; annual x perennial
  lines_per_cross   = 10,     # assumed
  selfing_rounds    = 5,      # assumed; from F1 to F6, one plant kept each round

  # --- Parent averages ---
  annual_yield       = sites[[growing_site]]$annual_yield,   # t/ha
  perennial_yield    = 0.5,   # t/ha, assumed: wild parents give little grain
  annual_survival    = sites[[growing_site]]$annual_survival,   # at each regrowth
  perennial_survival = 0.98,  # assumed: wild parents almost always regrow

  # --- Genetic variation, apart from the difference between the parents ---
  yield_variance    = sites[[growing_site]]$yield_variance,
  regrowth_variance = from_table("regrowth_ability_var"),

  # --- Genes for regrowth ---
  # 0 spreads the difference between the parents over all genes. With a number such as
  # 2, that many large genes carry the share below, and all other genes carry the rest.
  large_regrowth_genes = 0,
  large_regrowth_share = 0.8, # assumed

  # --- Regrowth ---
  # Fraction of first-crop yield kept = pnorm(intercept + slope * ability).
  # The slope comes from one dry Laos site and is used for both. Low confidence.
  kept_intercept = sites[[growing_site]]$kept_intercept,
  kept_slope     = from_table("regrowth_kept_slope"),
  ageing         = 0,         # assumed; ability lost at each regrowth after the first
  # Taken off the normal score above at each regrowth after the first. Unlike ageing,
  # it lowers yield but not survival.
  vigour_loss    = sites[[growing_site]]$vigour_loss,
  # Surviving plants fill the gaps until this share of the plants is left. Based
  # on Zhang et al. 2023: yield held while the regrowth rate stayed above 75%.
  full_yield_stand = 0.75,

  # --- Field trial ---
  reps           = 3,
  plants_per_rep = 100,       # assumed
  gxe_variance   = sites[[growing_site]]$gxe_variance,
  error_variance = sites[[growing_site]]$error_variance,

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

# --- Breeding strategies, used by 06_compare.R --------------------------------
# All strategies get the same resources and the same number of years. What is left after
# crossing, genotyping and the final trial goes into the first trial.
#
# THE COSTS ARE ASSUMPTIONS. They only make the strategies comparable and are not the
# cost of a real programme. What matters is their size relative to each other, above
# all a plot compared with genotyping a plant. Replace them with your own if you can.
breeding <- list(
  budget         = from_table("breeding_budget"),   # US$ for the whole programme, assumed
  cost_plot      = from_table("cost_plot"),         # per plot and harvest, assumed
  cost_genotype  = from_table("cost_genotype"),     # per plant, a published price
  cost_line      = from_table("cost_line"),         # per line, a published price
  cost_cross     = from_table("cost_cross"),        # per cross, assumed

  trial_harvests       = 3,     # assumed; harvests in each trial. The aim is yield over
                                # settings$years, so a trial sees only part of it
  generations_per_year = 2,     # assumed; crossing or selfing. Seck et al. 2024 use up to 4
  # How lines are chosen before the final trial, the same way in all strategies:
  #   "equal"  first-crop yield and regrowth count equally, each in units of its own
  #            spread between lines
  #   "total"  total yield over the harvests of the first trial decides
  # The final trial always goes by total yield. See "Two ways to
  # choose lines" in README.md.
  choose_by      = "equal",     # assumed
  n_parents      = 10,          # assumed; lines crossed after the first trial
  n_crosses      = 20,          # assumed; crosses in each round of crossing
  n_released     = 5,           # assumed; lines chosen after the final trial

  # Strategy A: share of the trial money spent on the first of its two trials
  field_first_share = 0.5,      # assumed
  # Strategies B and C
  candidates     = 300,         # assumed; plants genotyped in each of two rounds
  selected       = 20,          # assumed; plants kept from the first round
  final_lines    = 50,          # assumed; lines in the final trial
  markers_per_chromosome = from_table("markers_per_chromosome"),
  # Strategy B only
  backcrosses      = 1,         # 1 or 2 crosses to annual rice after the first trial
  n_annual_parents = 5          # assumed; best annual parents in a one-harvest trial
)
