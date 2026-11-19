#!/usr/bin/env Rscript
# ============================================================================
# CORE-2: "oncomodel_inputs" — decision-model parameter set
# R for HEOR and HTA — minimal companion dataset plan
#
# A 3-state model (Stable -> Progressed -> Dead) for the same fictitious
# "Condition X" / New Treatment vs Standard of Care used in CORE-1.
# Transitions map directly onto CORE-1's PFS (Stable->Progressed) and OS
# (->Dead) endpoints -- deliberately NOT pre-calibrated to CORE-1's
# empirical KM curve, so Chapter 27 (calibration/validation) has a real,
# non-trivial job to do.
#
# Produces SIX files, all parameter/reference tables (no patient-level
# rows):
#   1. model_states.csv              — state definitions
#   2. model_settings.csv            — cycle length, horizon, discount rates
#   3. transition_probabilities.csv  — monthly transition probs by arm,
#                                       with PSA distribution parameters
#   4. cost_inputs.csv                — monthly state cost by arm, PSA params
#   5. utility_inputs.csv             — state utility, PSA params
#   6. population_budget_impact.csv  — eligible population & uptake schedule
#   7. calibration_targets.csv        — KM survival % by month/arm, DERIVED
#                                        from CORE-1's actual baseline data
#                                        (requires CORE-1 to exist first)
# ============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(survival)
})

set.seed(20240502)
out_dir <- normalizePath(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(trailingOnly = FALSE), value = TRUE)[1])), "..", "data"), mustWork = FALSE)
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------------------
# 1. STATES
# ---------------------------------------------------------------------------
model_states <- data.frame(
  state_id = 1:3,
  state_name = c("Stable", "Progressed", "Dead"),
  description = c(
    "Pre-progression; maps to CORE-1's time_to_progression_months (PFS).",
    "Post-progression, alive; between CORE-1's progression and death times.",
    "Absorbing state; maps to CORE-1's time_to_event_months (OS)."
  ),
  absorbing = c(FALSE, FALSE, TRUE)
)
write.csv(model_states, file.path(out_dir, "model_states.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 2. MODEL SETTINGS (constants)
# ---------------------------------------------------------------------------
model_settings <- data.frame(
  parameter = c("cycle_length_months", "time_horizon_months", "discount_rate_costs",
                "discount_rate_qalys", "half_cycle_correction", "currency"),
  value = c("1", "120", "0.03", "0.03", "TRUE", "USD (illustrative)")
)
write.csv(model_settings, file.path(out_dir, "model_settings.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 3. TRANSITION PROBABILITIES (monthly, by arm) + PSA distribution params
#    NAIVE first-guess values (rough exponential approximation from
#    CORE-1's design hazards) -- intentionally not fitted to CORE-1's
#    actual KM curve. Beta distribution for PSA (natural for probabilities).
# ---------------------------------------------------------------------------
# Rough monthly hazard approximations (NOT the same as CORE-1's generating
# process -- a deliberate, honest starting guess for the model-builder to
# refine/calibrate, exactly like a real HTA submission's early model draft).
beta_params_from_mean_se <- function(mean, se) {
  # Method-of-moments Beta(alpha, beta) from a mean and SE
  var <- se^2
  common <- mean * (1 - mean) / var - 1
  alpha <- mean * common
  beta <- (1 - mean) * common
  data.frame(alpha = round(alpha, 2), beta = round(beta, 2))
}

trans_rows <- list(
  list(arm = "New Treatment",    from = "Stable",     to = "Progressed", mean = 0.055, se = 0.006),
  list(arm = "New Treatment",    from = "Stable",     to = "Dead",       mean = 0.006, se = 0.002),
  list(arm = "New Treatment",    from = "Progressed", to = "Dead",       mean = 0.085, se = 0.009),
  list(arm = "Standard of Care", from = "Stable",     to = "Progressed", mean = 0.080, se = 0.008),
  list(arm = "Standard of Care", from = "Stable",     to = "Dead",       mean = 0.009, se = 0.003),
  list(arm = "Standard of Care", from = "Progressed", to = "Dead",       mean = 0.110, se = 0.011)
)

transition_probabilities <- bind_rows(lapply(trans_rows, function(r) {
  bp <- beta_params_from_mean_se(r$mean, r$se)
  data.frame(
    arm = r$arm, from_state = r$from, to_state = r$to,
    monthly_prob_mean = r$mean, se = r$se,
    psa_distribution = "beta", psa_alpha = bp$alpha, psa_beta = bp$beta
  )
}))
write.csv(transition_probabilities, file.path(out_dir, "transition_probabilities.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 4. COST INPUTS (monthly, by arm + state) + PSA (gamma, natural for costs)
#    Loosely consistent with CORE-1's follow-up cost magnitudes.
# ---------------------------------------------------------------------------
gamma_params_from_mean_se <- function(mean, se) {
  shape <- (mean / se)^2
  scale <- se^2 / mean
  data.frame(shape = round(shape, 3), scale = round(scale, 2))
}

cost_rows <- list(
  list(arm = "New Treatment",    state = "Stable",     mean = 1450, se = 220),
  list(arm = "New Treatment",    state = "Progressed", mean = 2600, se = 400),
  list(arm = "Standard of Care", state = "Stable",     mean = 400,  se = 90),
  list(arm = "Standard of Care", state = "Progressed", mean = 1950, se = 350)
)
cost_inputs <- bind_rows(lapply(cost_rows, function(r) {
  gp <- gamma_params_from_mean_se(r$mean, r$se)
  data.frame(
    arm = r$arm, state = r$state, monthly_cost_mean = r$mean, se = r$se,
    psa_distribution = "gamma", psa_shape = gp$shape, psa_scale = gp$scale
  )
}))
# Dead state costs nothing ongoing, but add a one-off terminal-care cost row
terminal_care <- data.frame(
  arm = c("New Treatment", "Standard of Care"), state = "Dead (terminal care, one-off)",
  monthly_cost_mean = c(3200, 3200), se = c(500, 500),
  psa_distribution = "gamma",
  psa_shape = gamma_params_from_mean_se(3200, 500)$shape,
  psa_scale = gamma_params_from_mean_se(3200, 500)$scale
)
cost_inputs <- bind_rows(cost_inputs, terminal_care)
write.csv(cost_inputs, file.path(out_dir, "cost_inputs.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 5. UTILITY INPUTS (by state) + PSA (beta)
#    Consistent with CORE-1's observed utility means by severity/proximity.
# ---------------------------------------------------------------------------
util_rows <- list(
  list(state = "Stable",     mean = 0.80, se = 0.03),
  list(state = "Progressed", mean = 0.55, se = 0.04),
  list(state = "Dead",       mean = 0.00, se = 0.00)
)
utility_inputs <- bind_rows(lapply(util_rows, function(r) {
  if (r$se == 0) {
    data.frame(state = r$state, utility_mean = r$mean, se = r$se,
               psa_distribution = "fixed", psa_alpha = NA, psa_beta = NA)
  } else {
    bp <- beta_params_from_mean_se(r$mean, r$se)
    data.frame(state = r$state, utility_mean = r$mean, se = r$se,
               psa_distribution = "beta", psa_alpha = bp$alpha, psa_beta = bp$beta)
  }
}))
write.csv(utility_inputs, file.path(out_dir, "utility_inputs.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 6. POPULATION / BUDGET IMPACT INPUTS (Ch23)
#    A small eligible population with a 5-year uptake schedule for New
#    Treatment displacing Standard of Care.
# ---------------------------------------------------------------------------
years <- 1:5
budget_impact <- data.frame(
  year = years,
  eligible_population = round(12000 * (1 + 0.02)^(years - 1)),
  new_treatment_uptake_share = c(0.05, 0.15, 0.28, 0.40, 0.48),
  standard_of_care_share = c(0.95, 0.85, 0.72, 0.60, 0.52)
)
write.csv(budget_impact, file.path(out_dir, "population_budget_impact.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 7. CALIBRATION TARGETS -- DERIVED from CORE-1's actual data (requires
#    CORE-1's oncotrial_baseline.csv to already exist). KM survival % at
#    each 3-month landmark, by arm, for Ch27's calibration exercise: the
#    model-builder adjusts transition_probabilities.csv until the model's
#    simulated OS/PFS curves land close to these targets.
# ---------------------------------------------------------------------------
core1_path <- normalizePath(file.path(out_dir, "..", "..", "CORE1_oncotrial_dataset", "data", "oncotrial_baseline.csv"), mustWork = FALSE)
if (file.exists(core1_path)) {
  b <- read.csv(core1_path)
  landmarks <- seq(0, 36, by = 3)

  km_targets <- function(time_col, event_col, label) {
    km <- survfit(Surv(b[[time_col]], b[[event_col]]) ~ b$arm)
    s <- summary(km, times = landmarks, extend = TRUE)
    data.frame(
      endpoint = label,
      arm = sub("^.*=", "", s$strata),
      month = s$time,
      survival_pct = round(s$surv * 100, 1)
    )
  }
  calibration_targets <- bind_rows(
    km_targets("time_to_progression_months", "progression_event_indicator", "PFS (progression-free)"),
    km_targets("time_to_event_months", "event_indicator", "OS (overall survival)")
  )
  write.csv(calibration_targets, file.path(out_dir, "calibration_targets.csv"), row.names = FALSE)
  cat(" - calibration_targets.csv:     ", nrow(calibration_targets), "rows (derived from CORE-1)\n")
} else {
  cat(" ! calibration_targets.csv SKIPPED -- CORE-1's oncotrial_baseline.csv not found at:\n   ", core1_path, "\n   Run CORE-1's generator first, then re-run this script.\n")
}

cat("Done. Files written to:", normalizePath(out_dir), "\n")
cat(" - model_states.csv\n - model_settings.csv\n - transition_probabilities.csv\n")
cat(" - cost_inputs.csv\n - utility_inputs.csv\n - population_budget_impact.csv\n")
