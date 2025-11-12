# ==== 07_figures.R ====
message("Rendering figures...")

suppressPackageStartupMessages({
  library(ggplot2)
  library(readr)
  library(dplyr)
  library(tidyr)
  library(scales)
})

# 1. Load data ----
disc <- read_csv("data/processed/indicators_discretized.csv", show_col_types = FALSE)
theme_map <- read_csv("results/theme_map_seriation.csv", show_col_types = FALSE)

# 2. Load transition matrices ----
P_matrices <- read_csv("results/P_matrices_by_indicator.csv", show_col_types = FALSE)

# 3. Visualize transition probabilities as heatmaps ----
fig_dir <- "figures"
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

p <- ggplot(P_matrices, aes(x = bin, y = next_state, fill = prob)) +
  geom_tile(color = "white") +
  scale_fill_gradient(low = "#f7fbff", high = "#08306b", na.value = "grey90") +
  facet_wrap(~ indicator, ncol = 2) +
  labs(
    title = "Markov Transition Probabilities by Indicator",
    x = "Current State (Bin)",
    y = "Next State (Bin)",
    fill = "Transition\nProbability"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    strip.text = element_text(face = "bold")
  )

ggsave("figures/P_matrix_heatmap.png", p, width = 10, height = 6, dpi = 300)
message("Wrote figures/P_matrix_heatmap.png")

# 4. Optional: SDG sector aggregation (requires Step 3A metadata)
if (file.exists("data/metadata/indicator_sdg_map.csv")) {
  message("Aggregating by SDG sector...")
  
  sdg_map <- read_csv("data/metadata/indicator_sdg_map.csv", show_col_types = FALSE)
  joined <- left_join(theme_map, sdg_map, by = "indicator")
  
  agg <- joined %>%
    count(sdg_sector, theme, name = "count")
  
  heat_sdg <- ggplot(agg, aes(x = theme, y = sdg_sector, fill = count)) +
    geom_tile(color = "white") +
    scale_fill_gradient(low = "lavender", high = "purple4") +
    labs(title = "Theme–SDG Sector Associations",
         x = "Theme", y = "SDG Sector", fill = "Count") +
    theme_minimal(base_size = 11)
  
  ggsave("figures/sector_association_heatmap.png", heat_sdg, width = 9, height = 5, dpi = 300)
  message("Wrote figures/sector_association_heatmap.png")
  
  top_partners <- agg %>%
    group_by(sdg_sector) %>%
    slice_max(order_by = count, n = 3)
  
  write_csv(top_partners, "results/sector_top_partners.csv")
  message("Wrote results/sector_top_partners.csv")
}

message("All figures rendered successfully.")

