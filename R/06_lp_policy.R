
# 06_lp_policy.R
# Budget-uplift LP with group minimum-uplift fairness constraints.

set.seed(47)

suppressPackageStartupMessages({
  library(tidyverse)
  library(lpSolve)
})

# Placeholder example: 3 regions x 2 actions, maximize uplift under budget B with fairness.
regions <- c("LIC", "LMIC", "HIC")
actions <- c("A1","A2")

# Expected uplift per region-action (toy numbers; replace with modeled effects)
U <- matrix(c(
  0.08, 0.06,
  0.05, 0.04,
  0.03, 0.02
), nrow = length(regions), byrow = TRUE, dimnames = list(regions, actions))

cost <- c(A1 = 1.0, A2 = 0.7)
B <- 2.0  # budget
tau <- c(LIC = 0.05, LMIC = 0.035, HIC = 0.02)  # minimum uplift per group

# Decision vars x_{r,a} >= 0
# Objective: maximize sum_r,a U[r,a] * x_{r,a}
obj <- as.vector(U)

# Constraints:
# 1) Budget: sum_a cost[a] * sum_r x_{r,a} <= B
A_budget <- matrix(rep(cost, each = nrow(U)), nrow = 1)
b_budget <- B

# 2) Fairness: for each region r, sum_a U[r,a] * x_{r,a} >= tau[r]
A_fair <- lapply(1:nrow(U), function(r){
  row <- rep(0, length(obj))
  idx <- ((r-1)*ncol(U)+1):(r*ncol(U))
  row[idx] <- U[r,]
  row
}) %>% do.call(rbind, .)
b_fair <- as.numeric(tau)

# Combine constraints: Ax <= b and Ax >= b -> convert >= to <= by multiplying -1
A <- rbind(A_budget, -A_fair)
dir <- c("<=", rep("<=", nrow(A_fair)))
b <- c(b_budget, -b_fair)

sol <- lp(direction = "max",
          objective.in = obj,
          const.mat = A,
          const.dir = dir,
          const.rhs = b,
          compute.sens = TRUE)

print(sol$status)
print(sol$objval)
x <- matrix(sol$solution, nrow = nrow(U), byrow = TRUE, dimnames = list(regions, actions))
print(x)

write.csv(x, "results/lp_solution_toy.csv", row.names = TRUE)
