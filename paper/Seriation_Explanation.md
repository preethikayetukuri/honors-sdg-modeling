
# Understanding the Seriation Example (Professor's Code) — and How We Adapt It to SDGs

## What the example does

1) **Loads data** and selects a feature subset.
2) **Exploratory boxplots** relating a target (LOYALTY) to predictors (ECONOMY, OPENNESS, ...).
3) **Fits multiple linear models**: with/without certain predictors, and with interactions.
4) **Splits data by a grouping variable** `QSB`, then fits the same model in each subgroup.
5) **Extracts the coefficients** from each subgroup model, yielding a matrix: *subgroup × coefficients*.
6) **Applies seriation** to reorder rows/columns so similar patterns are adjacent.
7) **Visualizes with `bertinplot`**, revealing **block structure** (clusters) among subgroups and coefficients.

## How we adapt this to SDGs

- Replace `LOYALTY` with an **SDG indicator outcome** (or a summary like upward-move rate).
- Replace the predictors with other **indicators/covariates**.
- Replace `QSB` subgroup with **country**, **region**, or **income group**.
- Fit models per subgroup (e.g., per region), collect **coefficients**, and **seriate** the resulting matrix.
- Alternatively, compute **correlations among indicators** across countries and seriate the **association matrix** (this is implemented in `R/03_seriation_clustering.R`).

This lets us discover **natural clusters** of indicators/SDGs that move together, giving you an efficient set of **themes** to organize all 17 goals.
