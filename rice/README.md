# Rice

A first simulation of perennial rice. It creates virtual annual and perennial
parents, crosses them, and follows yield, regrowth and plant survival over five
harvests from one planting.

**It has not been checked against field results yet**, so don't use it to choose
a breeding strategy. The next step is to compare it with the perennial variety
PR23.

## Files

| File | What it is |
|---|---|
| [`settings.R`](settings.R) | Every value you might change. Most people only need this file |
| [`parameters.csv`](parameters.csv) | Starting values with their range, source and confidence |
| [`01_estimate.R`](01_estimate.R) | Calculates the starting values from the trial data |
| [`02_founders.R`](02_founders.R) | Creates the parents and the lines from crossing them |
| [`03_example.R`](03_example.R) | Runs the example and writes `results/` |
| [`data/`](data/) | The Laos trial data, with credit and known problems |

The regrowth, survival and trait functions are in [`shared/`](../shared/), so
other crops can use them.

## Run it

You need R and [AlphaSimR](https://cran.r-project.org/package=AlphaSimR). From
this folder:

```
Rscript 03_example.R
```

It takes about half a minute. To recreate the starting values, run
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

## Main assumptions

- **The correlation between yield and regrowth is not known.** Test the whole
  range from -0.4 to 0.7.
- **Regrown crops keep little yield.** The relationship comes from 10 lines at one
  site in Laos, where regrown crops averaged 37% of the first crop. PR23 kept 86%
  in its second year at an irrigated site in China. The model will probably
  predict too steep a decline for PR23.
- **The parents are partly guessed.** Annual yield comes from one variety, RD23.
  The yield and survival of the perennial parents are assumed.
- **Not modelled:** sterility of the F1 plants, differences between sites, pests
  and cold. Survival does not fall with age unless you set `ageing`.
