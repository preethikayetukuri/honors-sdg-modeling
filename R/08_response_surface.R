
# 08_response_surface.R
# Response-surface tuning over (alpha smoothing, K states, horizon h)

set.seed(48)

suppressPackageStartupMessages({
  library(tidyverse)
})

# Placeholder: create a grid and simulate fake log-loss values to illustrate structure
grid <- expand_grid(alpha = c(0, 0.5, 1.0, 2.0),
                    K = c(3,4,5),
                    h = c(1,2)) %>%
  mutate(logloss = 0.3 + 0.02*(K-4)^2 + 0.01*(alpha-1)^2 + 0.015*(h-1)^2 + rnorm(n(),0,0.005))

write_csv(grid, "results/rsm_grid_example.csv")
message("Wrote results/rsm_grid_example.csv")
