# 02_preprocess_discretize.R — robust multi-indicator preprocessing

suppressPackageStartupMessages({
  library(dplyr); library(readr); library(janitor); library(tidyr)
})

message("Preprocessing and discretizing indicators...")

wb <- read_csv("data/raw/worldbank_indicators_raw.csv", show_col_types = FALSE) |>
  clean_names()

id_cols <- c("country","iso2c","iso3c","year","status","lastupdated",
             "region","income","lending","capital","longitude","latitude")

# candidate numeric indicators (exclude id/coords/year)
ind_cols <- setdiff(names(wb), id_cols)
ind_cols <- ind_cols[vapply(wb[ind_cols], is.numeric, logical(1))]

# coverage: keep indicators with >= 5% non-missing rows (looser)
num_rows <- nrow(wb)
cov_tbl <- wb |>
  summarise(across(all_of(ind_cols), ~ mean(!is.na(.x)))) |>
  tidyr::pivot_longer(everything(), names_to = "indicator", values_to = "prop_non_missing") |>
  arrange(desc(prop_non_missing))

keep <- cov_tbl |> filter(prop_non_missing >= 0.05) |> pull(indicator)

# fallback: ensure at least 3 indicators by non-missing count
if (length(keep) < 3) {
  message("Few indicators passed threshold; falling back to the top non-empty ones.")
  top_avail <- wb %>%
    summarise(across(all_of(ind_cols), ~ sum(!is.na(.x)))) %>%
    tidyr::pivot_longer(everything(), names_to = "indicator", values_to = "nnz") %>%
    arrange(desc(nnz)) %>%
    filter(nnz > 0)
  
  keep <- top_avail %>%
    slice_head(n = max(3, min(10, nrow(top_avail)))) %>%
    pull(indicator)
}


message("Keeping ", length(keep), " indicators: ",
        paste(head(keep, 12), collapse = ", "),
        if (length(keep) > 12) paste0(" ... +", length(keep)-12) else "")

long <- wb |>
  select(all_of(c("country","iso2c","year", keep))) |>
  pivot_longer(cols = all_of(keep), names_to = "indicator", values_to = "value") |>
  filter(!is.na(value)) |>
  group_by(indicator) |>
  mutate(
    bin = cut(value, breaks = 5, labels = 1:5),
    bin = as.integer(as.character(bin))
  ) |>
  ungroup()

write_csv(long, "data/processed/indicators_discretized.csv")
message("Wrote data/processed/indicators_discretized.csv")
