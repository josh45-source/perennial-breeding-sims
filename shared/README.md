# Shared

R functions used by more than one crop.

| File | What it does |
|---|---|
| [`perennial.R`](perennial.R) | Survival, regrowth and yield over repeated harvests. Needs only R |
| [`traits.R`](traits.R) | Two linked genetic traits that differ between annual and perennial parents. Uses AlphaSimR |
| [`genomic.R`](genomic.R) | Predicts lines from their markers, and measures gene diversity. Needs only R |

To check them, run `Rscript tests/test_shared.R` from the repository folder.
