# R/04_markov_transitions.R
# Step 4: Build Markov transition matrices

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
})

message("Building Markov transition matrices...")

disc <- read_csv("data/processed/indicators_discretized.csv", show_col_types = FALSE)

# Compute transition probabilities by indicator
P_matrices <- disc %>%
  group_by(indicator, country) %>%
  arrange(year) %>%
  mutate(next_state = lead(bin)) %>%
  filter(!is.na(next_state)) %>%
  count(indicator, bin, next_state, name = "count") %>%
  group_by(indicator, bin) %>%
  mutate(prob = count / sum(count)) %>%
  ungroup()

write_csv(P_matrices, "results/P_matrices_by_indicator.csv")

message("Wrote results/P_matrices_by_indicator.csv")
