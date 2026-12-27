# Rice

This folder will hold the perennial rice simulations: the settings, the
parameter values with their sources, the data, and the scripts that run and
compare breeding strategies.

There is no simulation here yet. So far it has the starting values:

| File | What it is |
|---|---|
| [`parameters.csv`](parameters.csv) | Each value with its range, source and confidence |
| [`01_estimate.R`](01_estimate.R) | The script that calculates the values and writes the table |
| [`data/`](data/) | The Laos trial data, with credit and known problems |

To recreate the table, run `Rscript 01_estimate.R` from this folder. It needs
only R.

In the table, `basis` says whether a value was calculated from the data,
published in a paper or assumed. `low` and `high` are a 95% interval for
calculated values, the published range for published values, and the range to
test for assumed values.
