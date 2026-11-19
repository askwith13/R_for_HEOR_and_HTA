# 02_import_model_inputs.R — load CORE-2's decision-model parameter set
suppressPackageStartupMessages(library(dplyr))

states <- read.csv("data/model_states.csv")
settings <- read.csv("data/model_settings.csv")
trans <- read.csv("data/transition_probabilities.csv")
costs <- read.csv("data/cost_inputs.csv")
utils <- read.csv("data/utility_inputs.csv")
budget <- read.csv("data/population_budget_impact.csv")
calib_targets <- read.csv("data/calibration_targets.csv")

stopifnot(all(na.omit(trans$psa_alpha) > 0), all(na.omit(trans$psa_beta) > 0))
stopifnot(all(na.omit(costs$psa_shape) > 0), all(na.omit(costs$psa_scale) > 0))

cat("Imported CORE-2: 3-state model (", paste(states$state_name, collapse=", "), ")\n")
cat("All PSA distribution parameters valid.\n")

run_markov <- function(arm_name, trans_df, n_cycles = 36) {
  P <- matrix(0, 3, 3, dimnames = list(c("Stable","Progressed","Dead"), c("Stable","Progressed","Dead")))
  sub <- trans_df %>% filter(arm == arm_name)
  for (i in 1:nrow(sub)) P[sub$from_state[i], sub$to_state[i]] <- sub$monthly_prob_mean[i]
  diag(P) <- 1 - rowSums(P)
  P["Dead","Dead"] <- 1
  state <- c(Stable = 1, Progressed = 0, Dead = 0)
  trace <- matrix(NA, n_cycles + 1, 3, dimnames = list(NULL, names(state)))
  trace[1, ] <- state
  for (t in 1:n_cycles) { state <- as.numeric(state %*% P); trace[t + 1, ] <- state }
  trace
}
