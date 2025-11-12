# run_pipeline.R — master runner for the SDG Honors project

message("=== SDG Honors Project: Pipeline start ===")

# Ensure folders exist
dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
dir.create("results", recursive = TRUE, showWarnings = FALSE)
dir.create("figures", recursive = TRUE, showWarnings = FALSE)

# ---- 1) Download raw data (multi-indicator) ----
message("[1/5] Downloading raw data...")
source("R/01_data_download.R")
stopifnot(file.exists("data/raw/worldbank_indicators_raw.csv"))

# ---- 2) Preprocess & discretize (now handles ALL indicators) ----
message("[2/5] Preprocessing & discretizing...")
source("R/02_preprocess_discretize.R")
stopifnot(file.exists("data/processed/indicators_discretized.csv"))

# Quick sanity log
try({
  d <- readr::read_csv("data/processed/indicators_discretized.csv", show_col_types = FALSE)
  message("   -> countries: ", dplyr::n_distinct(d$iso2c),
          " | indicators: ", dplyr::n_distinct(d$indicator),
          " | years: ", paste(range(d$year, na.rm = TRUE), collapse = "–"))
}, silent = TRUE)

# ---- 3) Seriation (data-driven theme map) ----
message("[3/5] Running seriation (theme map)...")
source("R/03_seriation_clustering.R")
stopifnot(file.exists("results/theme_map_seriation.csv"))
stopifnot(file.exists("results/assoc_seriated.csv"))

# ---- 4) Markov transitions ----
message("[4/5] Building Markov transition matrices...")
source("R/04_markov_transitions.R")
stopifnot(file.exists("results/P_matrices_by_indicator.csv"))

# ---- 5) Figures ----
message("[5/5] Rendering figures...")
source("R/07_figures.R")
stopifnot(file.exists("figures/P_matrix_heatmap.png"))

message("=== Pipeline completed successfully. ===")
