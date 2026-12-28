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

1. **The Phonengam 2012 yields are wrong, and appear to be a copy of the 2011
   yields.** The data author confirmed the error (L. J. Wade, personal
   communication, 28 December 2026). Of the 36 plots with a yield, 31 are
   identical in both years and the other 5 differ by 0.01 t/ha. The file averages 2.63 t/ha for 2012, but the paper reports
   0.17 t/ha for that site (which it calls Pakse). These 2012 yields are not
   used. The published average is used instead, only to show how poor a season
   can be. The correct line averages are in
   [`phonengam_2012_means.csv`](#phonengam_2012_meanscsv).
2. **The regrowth percentages at the two sites follow a very regular pattern.**
   Na Pok is exactly 2 points below Phonengam in 31 of 39 plots and equal in the
   other 8. The data author says the sites were scored separately, and that
   similar values are expected because regrowth is strongly heritable (L. J. Wade,
   personal communication, 28 December 2026). As a precaution, only line averages are used
   and no heritability is calculated from them.
3. **RD23 did not survive and was sown again in 2012.** Its 2012 yield is not
   regrowth, so RD23 is left out of the estimates.
4. **Regrowth yields at Na Pok 2012 are incomplete.** Lines 7 and 11 have none,
   and lines 8 and 9 each lack one plot.

The low yields in 2012 are not an error. These trials were essentially rainfed,
while perennial rice is usually reported from irrigated land.

## `phonengam_2012_means.csv`

Average grain yield of each entry at Phonengam in 2012, in t/ha. These replace the
wrong yields described above. `Entry` matches `laos_trials.csv`, and `M` means
missing.

**Credit:** L. J. Wade, The University of Queensland, personal communication,
28 December 2026, included with permission. Please also cite the paper (Samson et
al. 2018) and the dataset (Wade 2019), both given above.

- **There are no replicate data**, so plot error can't be estimated from this file.
- **FS_11 (entry 1) is missing.**
- **RD23 (entry 13) was sown again in 2012**, so its yield is not regrowth.
- **The lines barely differ:** 0.15 to 0.18 t/ha, rounded to 0.01. The averages show
  how poor the season was, but not which lines regrow better.

No script reads this file yet. The 11 perennial lines average 0.17 t/ha, the same as
the published average behind `regrowth_kept_mean_poor_season` in
[`parameters.csv`](../parameters.csv).

## `yunnan_2012_2013.csv`

Plot-level results for 22 rice entries at four sites in 2012 and 2013, with two
replicates: Jing Hong, Menglian and Simao in Yunnan, China, and Na Pok in Lao PDR. There
are 21 perennial lines from RD23 x *Oryza longistaminata*, including PR23, and one mutant,
TZ.

**Credit:** Wade, L. (2019). Data for Zhang et al. (2017), version 1. Mendeley Data.
https://doi.org/10.17632/n67tjb72yd.1. Licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

The trials are described in Zhang et al. (2017), *Field Crops Research* 207, 62-70.
https://doi.org/10.1016/j.fcr.2017.03.007

**Changes made here:** five columns of the `Combnied Data` sheet were saved as CSV and
renamed. Regrowth was changed from a fraction to %, and numbers were rounded to 3
decimals.

| Column | Meaning |
|---|---|
| `Env` | Site, year and season. J = Jing Hong, M = Menglian, S = Simao, N = Na Pok; 2 = 2012, 3 = 2013; D = dry season, W = wet season |
| `Entry` | Line name |
| `Rep` | Replicate |
| `Regrowth` | Plants that regrew, % |
| `Yield` | Grain yield, t/ha |

`NA` means not applicable or not recorded, and `M` means missing.

**Cautions**

1. **TZ is left out of the estimates.** It is a mutant of *O. sativa*, not a line from the
   cross with the wild parent.
2. **Line 137b has no data at Menglian and Simao.**
3. **137a gave no grain at Menglian in the first crop**, recorded as 0. It is kept in the
   estimates. Without it, the variance between lines would be 1.10 instead of 1.41.
4. **Only first crops are used for yield variances** (`J2D`, `M2D` and `S2D`). The link
   between yield and survival also uses the first crop at Na Pok (`N2W`).

## `yunnan_2014_2017.csv`

Plot-level results for nine entries at sites in Yunnan, China, from 2014 to 2017, with
three replicates.

**Credit:** Wade, L. (2019). *Data for: Genotype by environment interactions for
performance of perennial rice genotypes (Oryza sativa L./Oryza longistaminata) relative
to annual rice genotypes over regrowth cycles and locations in southern China*, version 1.
Mendeley Data. https://doi.org/10.17632/fy9z5n4ycg.1. Licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

The trials are described in Zhang et al. (2019), *Field Crops Research* 241, 107556.
https://doi.org/10.1016/j.fcr.2019.107556

**Changes made here:** five columns of the `9Gtrials` sheet were saved as CSV and
renamed. Numbers were rounded to 3 decimals.

The columns are as above, except:

- `Env` is a letter for the site (J = Jing Hong, P = Puer, H = Hongta, W = Wenshan,
  Y = Yuanyang, L = Lancang, D = Dehong), the last digit of the year, the season (D or W) and the
  number of the crop since planting. For example, `J4W2` is the second crop at Jing Hong,
  in the 2014 wet season.
- `Entry`: G1 = 264, G2 = Bt69, G3 = Bt71, G4 = 139A, G5 = mutant TZ, G6 = PR23,
  G7 = annual RD23 left to regrow, G8 = annual BN21 left to regrow, G9 = BN21 planted
  again each season.

Only RD23 (G7) is used so far, for the yield and survival of annual rice on irrigated land.

## `pr23_yunnan.csv`

Yields of the perennial variety PR23 from one planting, and of annual rice
replanted every season beside it, at three irrigated sites in Yunnan, China, from
2016 to 2020.

**Credit:** Zhang, S., et al. (2023). Sustained productivity and agronomic
potential of perennial rice. *Nature Sustainability* 6, 28-38.
https://doi.org/10.1038/s41893-022-00997-3. Licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

| Column | Meaning |
|---|---|
| `site` | Mengzhe, Menglian or Xinping |
| `harvest` | Harvest number, counted from planting |
| `season` | F or S = first or second season, then the year of the trial |
| `pr23_yield`, `annual_yield` | Grain yield, t/ha |
| `plants_regrown` | Regrowth rate, % |
| `pr23_yield_source` | `text` = given in the paper; `figure` = read from a chart |

**How the values were obtained:** the PR23 yields at Mengzhe are given in the text.
All other values were read by eye from Extended Data Fig. 4, so expect errors of
about 0.1 t/ha and 1 percentage point. Averages of the values read match those the
paper gives, to within 0.1 t/ha.

**Cautions**

1. The regrowth rate is treated as the share of the original plants still alive. It
   falls steadily from 100% to 71%, and the paper calls the loss of plants minor.
2. The figure starts Xinping in the second season of 2016. The paper says pests badly
   damaged the first regrown crop there in spring 2017, but the figure shows no low
   yield for it. Treat Xinping with care.
