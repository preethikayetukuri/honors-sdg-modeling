# 03_seriation_clustering.R — robust to presence/absence of value_interp

set.seed(44)
suppressPackageStartupMessages({
  library(tidyverse)
  library(seriation)
  library(scales)
  library(readr)
})

disc <- read_csv("data/processed/indicators_discretized.csv", show_col_types = FALSE)

# keep real countries only
disc <- disc %>% filter(!is.na(iso2c), nzchar(iso2c))

# choose numeric series for seriation:
# prefer value_interp if present; else use value
val_col <- if ("value_interp" %in% names(disc)) "value_interp" else "value"

# z-score within each indicator so scales are comparable
disc_z <- disc %>%
  group_by(indicator) %>%
  mutate(value_z = as.numeric(scale(.data[[val_col]]))) %>%
  ungroup()

# country x indicator matrix of mean standardized levels
feat <- disc_z %>%
  group_by(iso2c, indicator) %>%
  summarise(mean_level = mean(value_z, na.rm = TRUE), .groups = "drop") %>%
  pivot_wider(names_from = indicator, values_from = mean_level) %>%
  select(iso2c, where(~ !all(is.na(.x))))

stopifnot(!any(is.na(feat$iso2c)))
stopifnot(!any(duplicated(feat$iso2c)))

feat_m <- feat %>% column_to_rownames("iso2c") %>% as.matrix()
if (ncol(feat_m) == 0) stop("No indicator columns available after preprocessing.")

# association & seriation
assoc <- suppressWarnings(cor(feat_m, use = "pairwise.complete.obs"))
d <- as.dist(1 - assoc)
o <- seriate(d, method = "OLO")
ord <- get_order(o)
assoc_ord <- assoc[ord, ord, drop = FALSE]

dir.create("results", showWarnings = FALSE, recursive = TRUE)
write_csv(as_tibble(assoc_ord, rownames = "indicator"), "results/assoc_seriated.csv")

# cut dendrogram into K themes
hc <- hclust(d, method = "average")
K_themes <- min(as.integer(Sys.getenv("K_THEMES", unset = 7)), ncol(assoc))
clusters <- cutree(hc, k = K_themes)

theme_map <- tibble(
  indicator = colnames(assoc),
  theme     = unname(clusters[colnames(assoc)])
)
write_csv(theme_map, "results/theme_map_seriation.csv")

message("Wrote results/theme_map_seriation.csv and results/assoc_seriated.csv")

