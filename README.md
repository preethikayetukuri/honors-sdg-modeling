
# SDG Honors Project (R)

A reproducible research project to model United Nations Sustainable Development Goals (SDG) indicator transitions using **Markov chains**, **GLM/ANOVA**, and a **fairness-constrained linear program (LP)** — with **seriation** to derive efficient thematic groupings across all 17 SDGs.

## Quick Start

```bash
# clone repo and open in RStudio
R -e "install.packages(c('tidyverse','WDI','seriation','ggplot2','glmnet','broom','lpSolve','patchwork','janitor','scales'))"
R -e "install.packages('renv'); renv::init()"  # optional reproducibility
```

Then run, in order:

1. `R/01_data_download.R`  — download/select indicators (UN/WB), save to `data/raw/`
2. `R/02_preprocess_discretize.R`  — clean, interpolate, discretize into K states
3. `R/03_seriation_clustering.R`  — data-driven grouping of SDGs into ~5–7 themes
4. `R/04_markov_transitions.R`  — build P matrices per theme + spectral gap
5. `R/05_glm_equity.R`  — GLM/ANOVA contrasts by region/income/theme
6. `R/06_lp_policy.R`  — budget–uplift LP with fairness constraints
7. `R/07_figures.R`  — export final figure set to `figures/`
8. `R/08_response_surface.R`  — RSM tuning over (alpha, K, horizon)

Use `Makefile` targets to run the pipeline:
```bash
make data models figures paper
```

## Proposed Theme Mapping (editable)

- **Poverty & Inequality:** SDG1, SDG10
- **Food, Health & Wellbeing:** SDG2, SDG3
- **Education:** SDG4
- **Gender Equality:** SDG5
- **Water & Energy:** SDG6, SDG7
- **Work, Industry & Infrastructure:** SDG8, SDG9
- **Sustainable Consumption & Climate:** SDG12, SDG13
- **Life Below Water & On Land:** SDG14, SDG15
- **Institutions & Justice:** SDG16
- **Partnerships & Means:** SDG17

A seriation step (`R/03_seriation_clustering.R`) will **validate or adjust** this mapping using data-driven clusters.

## Folder Structure

```
R/
  01_data_download.R
  02_preprocess_discretize.R
  03_seriation_clustering.R
  04_markov_transitions.R
  05_glm_equity.R
  06_lp_policy.R
  07_figures.R
  08_response_surface.R
data/
  raw/
  processed/
figures/
results/
paper/
renv/
```

## Reproducibility

- `renv` for package versions
- `Makefile` with deterministic targets
- Seeds set in each script
