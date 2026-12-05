# Extracted from ch19_markov_cohort.typ, lines 265-287
# Section: == 19.7 Age-dependent transitions and background mortality
# Chapter: 19

library(heemod)

# Illustrative life-table lookup keyed on model_time (one cycle = 0.5 years,
# so age = start_age + 0.5 * model_time); values are ANNUAL probabilities
background_mortality <- function(model_time, start_age = 45) {
  age <- start_age + 0.5 * model_time
  dplyr::case_when(
    age < 50 ~ 0.01,
    age < 65 ~ 0.03,
    TRUE     ~ 0.08
  )
}

# Combine via additive hazards, cycle length = 0.5 years (6-month cycles).
# p_disease is already a per-cycle probability (as in this chapter's base case);
# the life-table probability is annual, so its hazard is scaled by the cycle length.
p_combined_death <- function(p_disease, model_time, cycle_length = 0.5) {
  h_disease <- -log(1 - p_disease)
  h_bg      <- -log(1 - background_mortality(model_time)) * cycle_length
  1 - exp(-(h_disease + h_bg))
}
