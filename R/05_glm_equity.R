
# 05_glm_equity.R
# GLM on upward moves with factors (region, income) and indicator/theme dummies.

set.seed(46)

suppressPackageStartupMessages({
  library(tidyverse)
  library(broom)
  library(janitor)
})

disc <- read_csv("data/processed/indicators_discretized.csv", show_col_types = FALSE)

# Create next-state and an upward-move indicator
df <- disc %>%
  arrange(iso2c, indicator, year) %>%
  group_by(iso2c, indicator) %>%
  mutate(state_next = lead(state)) %>%
  ungroup() %>%
  filter(!is.na(state), !is.na(state_next)) %>%
  mutate(upward = as.integer(state_next > state))

# Binomial GLM
m <- glm(upward ~ region + income + indicator, family = binomial, data = df)
summ <- broom::tidy(m, conf.int = TRUE)

dir.create("results", showWarnings = FALSE, recursive = TRUE)
write_csv(summ, "results/glm_upward_summary.csv")
message("Wrote results/glm_upward_summary.csv")
