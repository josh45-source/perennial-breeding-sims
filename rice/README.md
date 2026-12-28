# Rice

A first simulation of perennial rice. It creates virtual annual and perennial
parents, crosses them, and follows yield, regrowth and plant survival over five
harvests from one planting.

It also [compares three breeding strategies](#comparing-breeding-strategies) on the
same budget.

**It has been checked against only one variety, PR23**, so don't use it to choose a
breeding strategy for a real programme yet. With the irrigated setting, the model follows PR23's yield
well at the site used to fit it and less well at two others. With the default Laos
setting, regrown crops keep about half as much yield as PR23 did in China. See
[Check against PR23](#check-against-pr23).

## Files

| File | What it is |
|---|---|
| [`settings.R`](settings.R) | Every value you might change. Most people only need this file |
| [`parameters.csv`](parameters.csv) | Starting values with their range, source and confidence |
| [`01_estimate.R`](01_estimate.R) | Calculates the starting values from the trial data |
| [`02_founders.R`](02_founders.R) | Creates the parents and the lines from crossing them |
| [`03_example.R`](03_example.R) | Runs the example and writes `results/` |
| [`05_validate.R`](05_validate.R) | Compares the regrowth model with published PR23 yields |
| [`06_compare.R`](06_compare.R) | Compares three breeding strategies on the same budget |
| `strategy_a_field.R`, `strategy_b_backcross.R`, `strategy_c_genomic.R` | One script for each strategy |
| [`breeding_steps.R`](breeding_steps.R) | Crossing, trials, genotyping and their costs, shared by the strategies |
| [`data/`](data/) | The Laos and Yunnan trial data and PR23 yields, with credit and known problems |

The regrowth, survival and trait functions are in [`shared/`](../shared/), so
other crops can use them.

## Run it

You need R and [AlphaSimR](https://cran.r-project.org/package=AlphaSimR). From
the `rice` folder:

```
Rscript 03_example.R
```

It takes about half a minute. To simulate irrigated land with two harvests a year,
set `growing_site` to `"irrigated"` in `settings.R`. The example result uses the
default, `"laos"`. To recreate the starting values, run
`Rscript 01_estimate.R`, which needs only R.

In `parameters.csv`, `basis` says whether a value was calculated from the data,
published in a paper or assumed. `low` and `high` are a 95% interval for
calculated values, the published range for published values, and the range to
test for assumed values.

## How it works

1. **Parents.** Annual and perennial rice are simulated as two groups that
   separated long ago. Annual parents yield well and almost never regrow.
   Perennial parents regrow but yield little.
2. **Genes.** Each gene affects both first-crop yield and regrowth ability. The
   setting `cor_yield_regrowth` is the correlation between those two effects.
3. **New lines.** Annual x perennial F1 plants are selfed for five rounds, with
   no selection.
4. **Harvests.** Between harvests, each plant survives or dies depending on its
   line's regrowth ability. A regrown crop gives a fraction of the first-crop
   yield, and that fraction is higher in lines with better regrowth ability. Yield
   falls further once fewer than 75% of the plants are left.

## Example result

![Grain yield and share of plants alive over five harvests](results/example.png)

Averages of 10 runs, with a correlation of 0.1. "Best tenth" means the new lines
with the highest total recorded yield over the five harvests. The numbers are in
[`example_harvests.csv`](results/example_harvests.csv).

The same five years with each growing site, for a correlation of 0.1:

| | Laos, 5 harvests | Irrigated, 10 harvests |
|---|---|---|
| Perennial parents, second harvest | 0.24 t/ha | 0.49 t/ha |
| Best tenth of new lines, second harvest | 0.36 t/ha | 4.12 t/ha |
| Best tenth of new lines, total | 3.23 t/ha | 28.69 t/ha |
| Best tenth of new lines, plants alive at the end | 33% | 46% |

The irrigated numbers are in
[`example_irrigated_harvests.csv`](results/example_irrigated_harvests.csv). First
crops on irrigated land are about 2.4 times as large, because annual rice yields 7.8 t/ha
there and 2.9 t/ha in Laos. The best tenth is chosen separately for each site. On
irrigated land regrown crops make up most of the total, so the lines chosen are those
that survive well.

The correlation you set is not the one you see in the new lines
([`example_correlations.csv`](results/example_correlations.csv)):

| Correlation set | Correlation seen in new lines |
|---|---|
| -0.4 | -0.53 |
| 0.1 | -0.15 |
| 0.7 | 0.28 |

Yield genes come mostly from the annual parent and regrowth genes from the
perennial parent, so the two are inherited in opposition at first. Later rounds of
crossing can break that part of the link.

## Check against PR23

![Yield of PR23 and of the model over ten harvests at three sites](results/validation.png)

Yields are relative to annual rice replanted beside PR23 in the same season, with
the first harvest set to 1. This removes differences between seasons. The field
values are from Zhang et al. (2023). Averages over the regrown harvests:

| Site | PR23 in the field | Laos setting | Irrigated setting |
|---|---|---|---|
| Mengzhe (used to fit) | 0.69 | 0.42 | 0.69 |
| Menglian (test) | 0.87 | 0.40 | 0.73 |
| Xinping (test) | 0.80 | 0.40 | 0.71 |

- **With the Laos setting, regrown crops lose too much yield.**
- **The irrigated setting has two fitted values.** `kept_intercept` rises from -1.25 to
  0.11, so the first regrown crop keeps more yield. `vigour_loss` is 0.15, so each
  later crop yields a little less, while plants survive as before.
- **It follows most of the late decline.** At Mengzhe, PR23 fell to 0.38 by the tenth
  harvest and the model falls to 0.46. The typical error is 0.06 there, 0.16 at
  Menglian and 0.19 at Xinping, where yields went up and down.
- **`ageing` is still 0.** Using it instead gives similar yields, but it loses plants
  faster than PR23 did.

Limits of this check:

- PR23's plant survival is taken from the trials, not predicted, so only yield is
  tested. Yields in t/ha and the genetic part of the model are not tested.
- Menglian and Xinping are other sites in the same experiment with the same
  variety. They are a partial test, not an independent one. The irrigated
  setting is fitted to PR23, so these results can't confirm it.
- PR23 is one selected variety. In the irrigated setting, first-crop yields come from
  other trials in Yunnan, and the survival of perennial lines still comes from Laos.

Run `Rscript 05_validate.R` to repeat it. It needs only R. The numbers are in
[`validation.csv`](results/validation.csv) and
[`validation_errors.csv`](results/validation_errors.csv).

## Comparing breeding strategies

- **A: field selection.** Two rounds of repeated harvests in the field, no markers.
- **B: backcross with markers.** The best lines are crossed back to annual rice, and
  markers are used to keep regrowth.
- **C: genomic selection.** Markers are used to choose for yield and regrowth together.

All three get the same resources, enough for about 3,000 plot harvests, and the same time:
12 years, or 9 on irrigated land, where trials are faster. A spends everything on plots.
B and C spend about a quarter on genotyping 790 plants.

![Total yield of the best lines from each strategy, with many small genes or two large genes for regrowth](results/compare_large_genes.png)

True yield in t/ha added up over five years from one planting, for the best five lines
of each strategy. Averages of 100 repeats with 95% confidence intervals. The dashed line
is annual rice planted once. **The vertical scales differ between sites.**

### Which differences hold

- **Holds in almost every case: genomic selection comes first or shares first place.** It
  was never clearly behind field selection. It was clearly behind the backcross in one case:
  poor regrowth every year, two large genes, a correlation of -0.4 and lines chosen by
  total yield.
- **Depends on the genes: the place of the backcross.** With many small genes for regrowth,
  it came last at every site, apart from one tie with A. With two large genes that carry 80%
  of the difference between the parents, it matched or slightly passed field selection in
  Laos and beat it on irrigated land. With five, it was behind A in Laos and level with it or ahead on
  irrigated land.
- **Does not hold: beating annual rice replanted for every harvest.** Without counting the
  cost of replanting, that would give 14.6 t/ha in five years in Laos and 77.9 t/ha on
  irrigated land. The best strategy gave 12.4 and 76.1 t/ha. With poor regrowth every year,
  some strategies gave less than annual rice planted once.

**How many genes control regrowth in rice is not settled.** Hu et al. (2003,
[doi 10.1073/pnas.0630531100](https://doi.org/10.1073/pnas.0630531100)) found two main genes
for rhizomes, and 16 regions that affect them. Rhizomes are not the same as regrowth. In the
model the large genes simply add up, while those two genes only work together.

Average difference in t/ha, with a correlation of 0.1. "n.c." means not clear: the 95%
confidence interval includes zero.

| Genes for regrowth | | Laos | Irrigated | Poor regrowth every year |
|---|---|---|---|---|
| Many small | C minus A | +1.3 | +8.0 | +0.5 |
| Many small | B minus A | -1.4 | -3.7 | -0.2 |
| Two large | C minus A | +1.0 | +6.5 | +0.8 |
| Two large | B minus A | +0.3 | +3.6 | n.c. |
| Five large | C minus A | +1.5 | +8.7 | +1.1 |
| Five large | B minus A | -0.6 | n.c. | -0.3 |

All cases and correlations are in [`compare.csv`](results/compare.csv) and
[`compare_differences.csv`](results/compare_differences.csv).

Both marker strategies use up more diversity: in Laos at 0.1, with many small genes, the
lines in the final trial keep 72% (C) and 68% (B) of the gene diversity of the first lines,
against 87% for A.

### Two ways to choose lines

![Total yield of the best lines, with two ways of choosing lines before the final trial](results/compare.png)

Before the final trial, lines can be chosen by first-crop yield and regrowth, counted
equally, or by total yield in the first trial. Neither is known to be the better choice for a
breeder, so both are shown. Choosing by total yield mostly makes C's lead over A smaller. In
Laos with many small genes:

| C minus A, t/ha | -0.4 | 0.1 | 0.7 |
|---|---|---|---|
| Yield and regrowth equally | +0.9 | +1.3 | +1.7 |
| Total yield | n.c. | +0.3 | +0.9 |

The text and tables above use the first way unless they say otherwise. To change it, set
`choose_by` in [`settings.R`](settings.R).

### Checks

- **Annual rice that almost never regrows (0.5% instead of 12%) on irrigated land.** The
  order stays the same. With many small genes the backcross falls further behind A, by 7
  to 14 t/ha. With two large genes it still beats A, by 3 to 5 t/ha.
- **Resources and sizes, in Laos with many small genes.** The order stays the same with
  plots at half or double the cost (with fewer genotyped plants and a smaller final trial at
  double), another split of A's plots, fewer genotyped plants, or a larger final trial.
- **A second backcross makes B worse**, also with large genes.

### Limits

- **Costs are assumptions, not the cost of a real programme.** They are only there to give
  each strategy the same resources. What matters most is the cost of a plot compared with
  genotyping a plant, and here they are about equal.
- **Regrowth is easy to measure here.** Trials have 300 plants of each line and plant
  survival has no differences between sites or years, which helps all strategies.
- **The strategies are simple versions with assumed sizes.** None has been tuned to do its
  best.

### Run it

`Rscript 06_compare.R` takes about 35 minutes on 4 cores. For a quick try with 4 repeats,
run `Rscript 06_compare.R 4`, which overwrites the results. Costs and sizes are at the end
of [`settings.R`](settings.R). After changing any value, run it again to update the tables and
the figures.

## Main assumptions

- **The correlation between yield and regrowth is not known.** The middle value, 0.1,
  is close to what 12 lines in Laos (0.26) and 21 lines in Yunnan (-0.04) show together:
  0.06, with a 95% interval from -0.31 to 0.41. These are links between line averages, not
  genetic correlations. Test the whole range from -0.4 to 0.7.
- **First-crop yields differ between the growing sites.** The irrigated setting uses
  trials in Yunnan: 7.8 t/ha for annual rice, and lines that vary about nine times as much
  (variance 1.41, against 0.16 in Laos). The 21 lines are breeders' lines, and all were
  measured in one season.
- **Annual rice sometimes regrows on irrigated land.** 12% of RD23 plants regrew on
  average, but this comes from two of seven sites (65% and 17%). None regrew at the
  other five.
- **Regrown crops keep little yield in the Laos setting.** The relationship comes from 10 lines at one
  site in Laos, where regrown crops averaged 37% of the first crop. PR23 kept 86%
  in its second year at an irrigated site in China, and the check against PR23 shows the
  model loses too much yield.
- **A poor season can be much worse.** At Phonengam, the other Laos site with regrown
  crops in 2012, they gave only about 7% of the first crop. Set
  `growing_site` to `"poor"` to use this in every year, as a worst case. The value is in
  `parameters.csv` as `regrowth_kept_mean_poor_season`, and is not averaged with the 37%
  because the average would describe neither site.
- **The parents are partly guessed.** Annual yield and survival come from one variety, RD23.
  The yield and survival of the perennial parents are assumed.
- **Not modelled:** sterility of the F1 plants, differences between sites, pests
  and cold. Survival does not fall with age unless you set `ageing`.
