# Trial data

## `laos_trials.csv`

Plot-level results for 13 rice entries grown at three sites in Lao PDR in 2011
and 2012, with three replicates. Entries 1 to 12 are perennial rice lines and
entry 13 is the annual variety RD23.

**Credit:** Wade, L. (2019). *Performance of Perennial Rice in Lao PDR - Expl
Agric*, version 1. Mendeley Data. https://doi.org/10.17632/7dr2kxzdyb.1.
Licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

The trials are described in Samson et al. (2018), *Experimental Agriculture*
54, 592-603. https://doi.org/10.1017/S0014479717000266

**Changes made here:** the `data` sheet was saved as CSV and its row of units
was removed. No value was changed.

| Column | Meaning |
|---|---|
| `Year` | 1 = 2011 (planted crop), 2 = 2012 (regrowth) |
| `Site` | 1 = Xepon, 2 = Phonengam, 3 = Na Pok |
| `Env` | 1 = Xepon 2011, 2 = Phonengam 2011, 3 = Na Pok 2011, 4 = Phonengam 2012, 5 = Na Pok 2012 |
| `Entry` | Line number, 13 = RD23 |
| `Rep` | Replicate |
| `Flower` | Days to flowering |
| `Height` | Plant height, cm |
| `Ratoon` | Plants that regrew, % |
| `Panicles` | Panicles per plant |
| `Straw` | Straw dry weight, t/ha |
| `Yield` | Grain yield, t/ha |

`M` means missing and `n.a.` means not applicable.

## Problems found in the file

1. **The Phonengam 2012 yields appear to be a copy of the 2011 yields.** Of the
   36 plots with a yield, 31 are identical in both years and the other 5 differ
   by 0.01 t/ha. The file averages 2.63 t/ha for 2012, but the paper reports
   0.17 t/ha for that site (which it calls Pakse). These 2012 yields are not
   used.
2. **The regrowth percentages do not look like independent plot measurements.**
   Na Pok is exactly 2 points below Phonengam in 31 of 39 plots and equal in the
   other 8. Only line averages are used, and no heritability is
   calculated from them.
3. **RD23 did not survive and was sown again in 2012.** Its 2012 yield is not
   regrowth, so RD23 is left out of the estimates.
4. **Regrowth yields at Na Pok 2012 are incomplete.** Lines 7 and 11 have none,
   and lines 8 and 9 each lack one plot.
