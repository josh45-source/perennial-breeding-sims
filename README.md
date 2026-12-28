# perennial-breeding-sims

Open AlphaSimR simulations for breeding perennial crops, starting with rice.

## Purpose

Perennial crops regrow after harvest, so one planting can be harvested for
several seasons or years. Breeding them means selecting for regrowth and
survival as well as yield. This project aims to simulate different breeding
strategies for perennial crops and compare them on the same budget. Rice comes
first, and other crops, such as Kernza, may follow.

## Status

**This is early work, and it is not advice for real breeding programmes.** The results
depend on several assumed values, and the model has been checked against only one
perennial variety.

## Main findings

- **Genomic selection came first, or shared first place, in almost every case tested.**
  It was compared with field selection and with a marker-assisted backcross to annual
  rice, each with the same resources and time.
- **The place of the backcross depends on the genes for regrowth.** With many small genes
  it came last, apart from one tie. With two large genes it matched or slightly passed
  field selection in Laos and beat it on irrigated land. Which case is true for rice is
  not settled.
- **No strategy beat annual rice replanted for every harvest** on total yield over five
  years. The cost of replanting is not counted.
- **The irrigated setting follows most of the yield decline of the variety PR23**, but
  that is only a partial test. The setting was fitted to PR23 at one site and tested at
  two others in the same experiment.

![Total yield of the best lines from each strategy, with many small genes or two large genes for regrowth](rice/results/compare_large_genes.png)

True yield in t/ha added up over five years from one planting, for the best five lines
of each strategy. Averages of 100 repeats with 95% confidence intervals. The vertical
scales differ between sites. The [rice page](rice/README.md) has the methods, all results
and the limits.

## Done and next

**Done**

- [Starting values for rice](rice/parameters.csv) from published field trials
- [Rice simulation](rice/README.md#how-it-works) of yield, regrowth and survival over
  repeated harvests
- [Check against PR23](rice/README.md#check-against-pr23)
- [Comparison of three breeding strategies](rice/README.md#comparing-breeding-strategies)

**Next**

1. [Outside review](https://github.com/josh45-source/perennial-breeding-sims/issues/6) of
   the assumptions, code and results. Comments are welcome there.
2. [Version 1.0](https://github.com/josh45-source/perennial-breeding-sims/issues/7), with
   a DOI so that it can be cited
3. [A second crop](https://github.com/josh45-source/perennial-breeding-sims/issues/8),
   starting with Kernza

## Structure

| Folder | What it holds |
|---|---|
| [`rice/`](rice/) | The rice simulations, their settings and their data sources |
| [`shared/`](shared/) | R functions used by more than one crop |
| [`tests/`](tests/) | Quick checks of the shared functions |
| [`docs/`](docs/) | Guides and notes on methods and assumptions (none yet) |

## Use of AI

This project is developed with AI assistance. Claude, an AI model made by
Anthropic, helps to draft code and documentation, including this README.
Joshua directs the project and decides what is included or not.

## Credits

The simulations are built with
[AlphaSimR](https://cran.r-project.org/package=AlphaSimR), and we plan to adapt
[plant breeding scripts](https://github.com/HighlanderLab/jbancic_alphasimr_plants)
published by Jon Bančič, Philip Greenspoon, Chris Gaynor and Gregor Gorjanc.
Please cite their work if you use this repository:

- Gaynor, R. C., Gorjanc, G., & Hickey, J. M. (2021). AlphaSimR: an R package
  for breeding program simulations. *G3: Genes, Genomes, Genetics*, 11(2),
  jkaa017. <https://doi.org/10.1093/g3journal/jkaa017>
- Bančič, J., Greenspoon, P., Gaynor, R. C., & Gorjanc, G. (2025). Plant
  breeding simulations with AlphaSimR. *Crop Science*, 65(1), e21312.
  <https://doi.org/10.1002/csc2.21312>

[`REFERENCES.md`](REFERENCES.md) lists every paper and dataset used, with links and data
licences.

**Thanks** to Professor Len Wade of The University of Queensland, who published the Laos
and Yunnan trial data openly, confirmed an error in one file and provided the corrected
line averages.

This is an independent project. It is not affiliated with or endorsed by the authors of
these works or the people thanked here.

## Citing this repository

See [`CITATION.cff`](CITATION.cff), or use **Cite this repository** on GitHub.

## License

The code is under the [MIT](LICENSE) licence. The trial data have their own licences and
credits, given in [`rice/data/README.md`](rice/data/README.md).
