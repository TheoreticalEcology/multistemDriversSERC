# multistemDriversSERC

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25305988.svg)](https://doi.org/10.5281/zenodo.25305988)

Data and R code for: Trautner, O., Hartig, F., Shue, J., McMahon, S. & de Souza Leite, M. (submitted). *What makes woody plants have more than one stem? Investigating multi-stem architecture in a temperate forest.* Basic and Applied Ecology. [citation to be added]

## How to run

Open `multistemDriversSERC.Rproj`. Run the R scripts with `Rscript scripts/<file>` from the repo root. Render the qmd files with `quarto render <file>` in `scripts/`.

| Script | What it does | Main output |
|---|---|---|
| `01_clean.R` | Cleans census 1; assigns life forms; excludes lianas and unidentified individuals | `data/clean/serc_stem.Rdata`, `serc_tree.Rdata` |
| `02_neighborhood_density.R` | Neighbourhood density and overtopping basal area (forestexplorR) | `data/clean/neighborhood_census1.Rdata` |
| `03_soil_moisture.R` | Kriging of soil moisture | `data/clean/soil_moisture_kriged.Rdata`, `soil_moisture_grid.Rdata`, Table A.1 |
| `04_merge_data.R` | Merges all predictors | `data/clean/serc_analysis.Rdata` |
| `05_descriptive_results.qmd` | Community summary; beta-binomial size model; predictor correlations | `propMS_size_*.csv`, Tables B.4, E.1 |
| `06_stem_ratio_descriptive.qmd` | Stem ratio of the two largest stems | `stem_ratio_by_class_*.csv`, Fig. C.1 |
| `07_gam.qmd` | Species GAMs and diagnostics | `output/models/mods_mgcv.rds`, `gam_preds.csv`, Tables B.1–B.3 |
| `08_meta.qmd` | AMEs and meta-regressions | `ame_*.csv`, Tables D.1–D.3 |
| `09_figures.qmd` | Main and supplement figures | Figs. 1–3, B.1, B.2 |

`02_neighborhood_density.R` needs > 16 GB RAM; its output is included, so it can be skipped.

## Requirements

- R 4.5.2
- mgcv 1.9-3, glmmTMB 1.1.13, DHARMa 0.5.0, mgcViz 0.2.1, marginaleffects 1.0.0, metafor 5.2-1, ggeffects 2.3.1
- gstat 2.1.6, sf 1.0-23, terra 1.9-11, maptiles 0.11.0, tidyterra 1.3.1, ggspatial 1.1.11, rnaturalearthdata 1.0.0
- tidyverse 2.0.0, here 1.0.2, patchwork 1.3.2, GGally 2.4.0, ggrepel 0.9.8; Quarto
- forestexplorR: `remotes::install_github("sgraham9319/forestexplorR@fe85943")`

Full `sessionInfo()` is at the end of each HTML report.

## Outputs

| Paper | File |
|---|---|
| Fig. 1 | `output/figures/main/fig1_site_soilmoisture.{pdf,png}` |
| Fig. 2 | `output/figures/main/fig2_species_overview.{pdf,png}` |
| Fig. 3 | `output/figures/main/fig3_gam_meta.{pdf,png}` |
| Table A.1 | `output/tables/supplement/tableA1_kriging_variogram_cv.csv` |
| Fig. B.1 (shrubs) | `output/figures/supplement/figB1_gam_ci_shrubs.{pdf,png}` |
| Fig. B.2 (trees) | `output/figures/supplement/figB2_gam_ci_trees.{pdf,png}` |
| Tables B.1–B.4 | `output/tables/supplement/tableB1…B4_*.csv` |
| Fig. C.1 | `output/figures/supplement/figC1_stem_ratio_species.pdf` |
| Tables D.1–D.3 | `output/tables/supplement/tableD1…D3_*.csv` |
| Table E.1 | `output/tables/supplement/tableE1_betabinomial_size.csv` |
| k = 4 vs. k = 8, DHARMa residuals | `output/{tables,figures}/additional/` |

## Data

See [`data/raw/README.md`](data/raw/README.md) for sources and life-form classification.

## Notes

- The last printed digit of meta-regression results (AMEs, τ², Q, p) can vary between runs.
- HTML reports of scripts 05–09 are written to the repository root.

## Licence

- Code: MIT (see `LICENSE`).
- Data licence: to be confirmed (pending permission from data owners).

## How to cite

Trautner, O., Hartig, F., Shue, J., McMahon, S. & de Souza Leite, M. (2026). multistemDriversSERC: Code and data for: What makes woody plants have more than one stem? Investigating multi-stem architecture in a temperate forest (v1.0.0). Zenodo. https://doi.org/10.5281/zenodo.25305988
