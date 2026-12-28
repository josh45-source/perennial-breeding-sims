# Rice

A first simulation of perennial rice. It creates virtual annual and perennial
parents, crosses them, and follows yield, regrowth and plant survival over five
harvests from one planting.

**It has been checked against only one variety, PR23**, so don't use it to choose a
breeding strategy yet. With the irrigated setting, the model follows PR23's yield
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
| [`data/`](data/) | The Laos trial data and PR23 yields, with credit and known problems |

The regrowth, survival and trait functions are in [`shared/`](../shared/), so
other crops can use them.

## Run it

You need R and [AlphaSimR](https://cran.r-project.org/package=AlphaSimR). From
this folder:

```
Rscript 03_example.R
```

It takes about half a minute. To simulate irrigated land with two harvests a year,
set `growing_site` to `"irrigated"` in `settings.R`. The example below uses the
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

Averages of 10 runs, with a correlation of 0.3. "Best tenth" means the new lines
with the highest total recorded yield over the five harvests. The numbers are in
[`example_harvests.csv`](results/example_harvests.csv).

The same five years with each growing site, for a correlation of 0.3:

| | Laos, 5 harvests | Irrigated, 10 harvests |
|---|---|---|
| Perennial parents, second harvest | 0.25 t/ha | 0.45 t/ha |
| Best tenth of new lines, second harvest | 0.40 t/ha | 1.38 t/ha |
| Best tenth of new lines, total | 3.42 t/ha | 7.54 t/ha |
| Best tenth of new lines, plants alive at the end | 36% | 21% |

The irrigated numbers are in
[`example_irrigated_harvests.csv`](results/example_irrigated_harvests.csv). Plants
face the same risk at each harvest in both cases, so ten harvests leave fewer alive.
The best tenth is chosen separately for each site.

The correlation you set is not the one you see in the new lines
([`example_correlations.csv`](results/example_correlations.csv)):

| Correlation set | Correlation seen in new lines |
|---|---|
| -0.4 | -0.53 |
| 0.3 | -0.01 |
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
- PR23 is one selected variety. The irrigated setting still uses first-crop yields and
  plant survival from Laos.

Run `Rscript 05_validate.R` to repeat it. It needs only R. The numbers are in
[`validation.csv`](results/validation.csv) and
[`validation_errors.csv`](results/validation_errors.csv).

## Main assumptions

- **The correlation between yield and regrowth is not known.** Test the whole
  range from -0.4 to 0.7.
- **Regrown crops keep little yield in the Laos setting.** The relationship comes from 10 lines at one
  site in Laos, where regrown crops averaged 37% of the first crop. PR23 kept 86%
  in its second year at an irrigated site in China, and the check above shows the
  model loses too much yield.
- **A poor season can be much worse.** At Phonengam, the other Laos site with regrown
  crops in 2012, they gave only about 7% of the first crop. The model does not
  include such seasons. The value is in `parameters.csv` as
  `regrowth_kept_mean_poor_season`, and is not averaged with the 37%
  because the average would describe neither site.
- **The parents are partly guessed.** Annual yield comes from one variety, RD23.
  The yield and survival of the perennial parents are assumed.
- **Not modelled:** sterility of the F1 plants, differences between sites, pests
  and cold. Survival does not fall with age unless you set `ageing`.
