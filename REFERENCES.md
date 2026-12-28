# References

Every paper and dataset used in this project. [`rice/parameters.csv`](rice/parameters.csv)
gives the source of each starting value, and [`rice/data/README.md`](rice/data/README.md)
describes the data files, the changes made to them and their known problems.

## Software and methods

- Gaynor, R. C., Gorjanc, G., & Hickey, J. M. (2021). AlphaSimR: an R package for breeding
  program simulations. *G3: Genes, Genomes, Genetics*, 11(2), jkaa017.
  <https://doi.org/10.1093/g3journal/jkaa017>

  Used for the genetics in every simulation.
- Bančič, J., Greenspoon, P., Gaynor, R. C., & Gorjanc, G. (2025). Plant breeding
  simulations with AlphaSimR. *Crop Science*, 65(1), e21312.
  <https://doi.org/10.1002/csc2.21312>

  We plan to adapt [their scripts](https://github.com/HighlanderLab/jbancic_alphasimr_plants).

## Trial data

These files have their own licences. The MIT licence of this repository covers only the code.

| Data | File here | Licence |
|---|---|---|
| Wade, L. (2019). *Performance of Perennial Rice in Lao PDR - Expl Agric*, version 1. Mendeley Data. <https://doi.org/10.17632/7dr2kxzdyb.1> | [`laos_trials.csv`](rice/data/laos_trials.csv) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Wade, L. J., The University of Queensland, personal communication, 28 December 2026. Corrected line averages for Phonengam 2012 | [`phonengam_2012_means.csv`](rice/data/phonengam_2012_means.csv) | Included with permission |
| Wade, L. (2019). *Data for Genotype by environment interactions for perennial rice derivatives (Oryza sativa L./Oryza longistaminata) in southern China and Laos*, version 1. Mendeley Data. <https://doi.org/10.17632/n67tjb72yd.1> | [`yunnan_2012_2013.csv`](rice/data/yunnan_2012_2013.csv) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Wade, L. (2019). *Data for: Genotype by environment interactions for performance of perennial rice genotypes (Oryza sativa L./Oryza longistaminata) relative to annual rice genotypes over regrowth cycles and locations in southern China*, version 1. Mendeley Data. <https://doi.org/10.17632/fy9z5n4ycg.1> | [`yunnan_2014_2017.csv`](rice/data/yunnan_2014_2017.csv) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Values taken from the text and a figure of Zhang et al. (2023), listed below | [`pr23_yunnan.csv`](rice/data/pr23_yunnan.csv) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

## Papers on perennial rice

- Samson, B. K., et al. (2018). Performance and survival of perennial rice derivatives
  (*Oryza sativa* L./*Oryza longistaminata*) in Lao PDR. *Experimental Agriculture*, 54(4),
  592-603. <https://doi.org/10.1017/S0014479717000266>

  Describes the Laos trials and gives the average yield at Phonengam in 2012.
- Zhang, S. L., et al. (2017). Genotype by environment interactions for grain yield of
  perennial rice derivatives (*Oryza sativa* L./*Oryza longistaminata*) in southern China and
  Laos. *Field Crops Research*, 207, 62-70. <https://doi.org/10.1016/j.fcr.2017.03.007>

  Describes the 2012-2013 trials.
- Zhang, S. L., et al. (2019). Genotype by environment interactions for performance of
  perennial rice genotypes (*Oryza sativa* L./*Oryza longistaminata*) relative to annual rice
  genotypes over regrowth cycles and locations in southern China. *Field Crops
  Research*, 241, 107556. <https://doi.org/10.1016/j.fcr.2019.107556>

  Describes the 2014-2017 trials.
- Zhang, S., Huang, G., Zhang, Y., et al. (2023). Sustained productivity and agronomic
  potential of perennial rice. *Nature Sustainability*, 6, 28-38.
  <https://doi.org/10.1038/s41893-022-00997-3>

  Yields of the variety PR23, used to fit the irrigated setting and check the model.
- Hu, F. Y., et al. (2003). Convergent evolution of perenniality in rice and sorghum.
  *Proceedings of the National Academy of Sciences*, 100(7), 4050-4054.
  <https://doi.org/10.1073/pnas.0630531100>

  Genes for rhizomes, the reason for testing a few large regrowth genes.

## Breeding methods and costs

- Seck, F., et al. (2024). Stochastic simulation to optimize rice breeding at IRRI.
  *Frontiers in Plant Science*, 15, 1488814. <https://doi.org/10.3389/fpls.2024.1488814>

  Size of the rice genome, numbers of genes and markers.
- Katiyar, S. K., et al. (2025). A unified global costing framework catalyzes strategic
  investment in rice breeding. *Frontiers in Plant Science*, 16, 1681605.
  <https://doi.org/10.3389/fpls.2025.1681605>

  Cost of a rice breeding programme and of selfing lines.
- CGIAR Excellence in Breeding (2022). *New 2022 pricing plan for genotyping services*.
  <https://excellenceinbreeding.org/node/178>

  Price of genotyping a plant.
