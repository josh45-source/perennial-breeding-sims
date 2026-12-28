# perennial-breeding-sims

Open AlphaSimR simulations for breeding perennial crops, starting with rice.

## Purpose

Perennial crops regrow after harvest, so one planting can be harvested for
several seasons or years. Breeding them means selecting for regrowth and
survival as well as yield. This project aims to simulate different breeding
strategies for perennial crops and compare them on the same budget. Rice comes
first, and other crops, such as Kernza, may follow.

## Status

This is early work. The repository holds the
[starting values for rice](rice/parameters.csv), estimated from published field
trials, and a [first rice simulation](rice/) that follows virtual parents and
their offspring over five harvests. A [first check against the perennial variety
PR23](rice/README.md#check-against-pr23) shows that the irrigated setting follows
most of its yield decline, but the test covers one variety in one experiment. A
[first comparison of three breeding strategies](rice/README.md#comparing-breeding-strategies)
depends on several assumed values and is being updated with new starting values, so
it is not advice for real programmes.

## Structure

| Folder | What it will hold |
|---|---|
| [`rice/`](rice/) | The rice simulations, their settings and their data sources |
| [`shared/`](shared/) | R functions used by more than one crop |
| [`tests/`](tests/) | Quick checks of the shared functions |
| [`docs/`](docs/) | Guides and notes on methods and assumptions |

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
  jkaa017. https://doi.org/10.1093/g3journal/jkaa017
- Bančič, J., Greenspoon, P., Gaynor, R. C., & Gorjanc, G. (2025). Plant
  breeding simulations with AlphaSimR. *Crop Science*, 65(1), e21312.
  https://doi.org/10.1002/csc2.21312

This is an independent project. It is not affiliated with or endorsed by the
authors of these works.

## Citing this repository

See [`CITATION.cff`](CITATION.cff), or use **Cite this repository** on GitHub.

## License

The code is under the [MIT](LICENSE) licence. The trial data have their own licences and
credits, given in [`rice/data/README.md`](rice/data/README.md).
