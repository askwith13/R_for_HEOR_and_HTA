#!/usr/bin/env Rscript
# ============================================================================
# CORE-1: "oncotrial_ipd" — synthetic patient-level RCT dataset
# R for HEOR and HTA — minimal companion dataset plan (see
# docs/minimal_dataset_plan.md in the book repo for the full design)
#
# Produces THREE files (all synthetic, no real patient/trial data):
#   1. oncotrial_baseline.csv     — 1 row/patient, randomised trial, n=400
#   2. oncotrial_followup.csv     — long format, 1 row/patient/visit
#   3. oncotrial_observational.csv — separate, NON-randomised cohort, n=300,
#                                     with deliberate confounding (for
#                                     Ch15's causal-inference methods)
#
# Fictitious indication throughout: "Condition X", a chronic
# progressive condition. Two arms: "New Treatment" vs "Standard of Care".
# Reproducible: set.seed(20240501) fixed below.
# ============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
})

set.seed(20240501)
# Run this script from inside its own scripts/ folder; output always goes
# to the sibling data/ folder regardless of the caller's working directory.
out_dir <- normalizePath(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(trailingOnly = FALSE), value = TRUE)[1])), "..", "data"), mustWork = FALSE)
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------------------
# 1. RANDOMISED TRIAL — BASELINE (n = 400, 1:1 randomisation)
# ---------------------------------------------------------------------------
n <- 400
patient_id <- sprintf("PT%04d", seq_len(n))
arm <- sample(c("New Treatment", "Standard of Care"), n, replace = TRUE)

age <- round(pmin(pmax(rnorm(n, mean = 62, sd = 10), 18), 90), 0)
sex <- sample(c("Male", "Female"), n, replace = TRUE, prob = c(0.48, 0.52))
severity <- sample(c("Mild", "Moderate", "Severe"), n, replace = TRUE,
                    prob = c(0.30, 0.45, 0.25))
severity_num <- recode(severity, "Mild" = 0, "Moderate" = 1, "Severe" = 2)
comorbidity_index <- rpois(n, lambda = 1.5)
site <- sample(sprintf("Site_%d", 1:6), n, replace = TRUE)
enrollment_date <- as.Date("2021-01-01") + sample(0:364, n, replace = TRUE)

# Time-to-event via Weibull AFT: treatment HR ~0.65, worse with severity/age/comorbidity.
# Administrative censoring at 36 months; additional random dropout censoring.
shape_w <- 1.3
lin_pred <- 0.35 * (arm == "New Treatment") * (-1) +  # protective if treated (see sign below)
            0.30 * severity_num +
            0.012 * (age - 62) +
            0.10 * comorbidity_index
# Convert to a scale parameter for rweibull via AFT-style linear predictor
scale_w <- 18 * exp(-lin_pred)  # baseline scale ~18 months, modulated by risk score
event_time_true <- rweibull(n, shape = shape_w, scale = scale_w)
dropout_time <- rexp(n, rate = 1 / 48)       # random administrative dropout
admin_censor <- 36
time_to_event <- pmin(event_time_true, dropout_time, admin_censor)
event_indicator <- as.integer(event_time_true <= pmin(dropout_time, admin_censor))
time_to_event <- round(time_to_event, 1)

# Progression (PFS) endpoint -- added so CORE-1 can drive a 3-state
# Stable -> Progressed -> Dead model (CORE-2) and partitioned-survival
# chapters: progression always precedes death for the same patient
# (progression_time_true = a random fraction of death_time_true), and
# both endpoints share the same censoring draws (same patient, same
# follow-up window).
progression_frac <- runif(n, min = 0.35, max = 0.90)
progression_time_true <- event_time_true * progression_frac
time_to_progression <- pmin(progression_time_true, dropout_time, admin_censor)
progression_event_indicator <- as.integer(progression_time_true <= pmin(dropout_time, admin_censor))
time_to_progression <- round(time_to_progression, 1)

baseline <- data.frame(
  patient_id, arm, age, sex, baseline_severity = severity,
  comorbidity_index, site, enrollment_date,
  time_to_progression_months = time_to_progression,
  progression_event_indicator,
  time_to_event_months = time_to_event,
  event_indicator,
  stringsAsFactors = FALSE
)

write.csv(baseline, file.path(out_dir, "oncotrial_baseline.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 2. RANDOMISED TRIAL — FOLLOW-UP (long format, visits every 3 months)
#    Only visits up to each patient's own observed time are generated.
#    Deliberate MAR missingness in utility_score/cost_* tied to severity.
# ---------------------------------------------------------------------------
visit_months <- seq(0, 36, by = 3)

followup_list <- vector("list", n)
for (i in seq_len(n)) {
  pid <- patient_id[i]
  sev <- severity_num[i]
  is_new_tx <- arm[i] == "New Treatment"
  last_t <- time_to_event[i]
  v <- visit_months[visit_months <= last_t]
  if (length(v) == 0) v <- 0  # always at least the baseline visit

  nv <- length(v)
  # Costs: drug cost higher on New Treatment; hospitalisation cost rises with severity
  # and spikes near the event; outpatient cost modest and fairly stable.
  cost_drug <- if (is_new_tx) rgamma(nv, shape = 6, scale = 350) else rgamma(nv, shape = 6, scale = 90)
  near_event <- as.integer(v >= (last_t - 3))
  cost_hosp <- rgamma(nv, shape = 1.2 + 0.8 * sev + 1.5 * near_event, scale = 450)
  cost_hosp[runif(nv) < (0.55 - 0.15 * sev)] <- 0  # many visits have no hospitalisation
  cost_outpatient <- rgamma(nv, shape = 3, scale = 60)

  # Utility: declines with severity and with proximity to the terminal event.
  base_u <- 0.85 - 0.12 * sev
  decline <- 0.015 * v / 3 - 0.10 * near_event
  tx_benefit <- if (is_new_tx) 0.03 else 0
  mean_u <- pmin(pmax(base_u - decline + tx_benefit, 0.05), 0.98)
  utility_score <- pmin(pmax(rnorm(nv, mean = mean_u, sd = 0.08), 0), 1)

  # PRO score (0-100), correlated with utility
  pro_score <- round(pmin(pmax(utility_score * 100 + rnorm(nv, 0, 6), 0), 100), 0)

  # Adverse event flag: somewhat more frequent on New Treatment, especially early visits
  ae_prob <- ifelse(is_new_tx, 0.18, 0.09) * ifelse(v <= 6, 1.4, 0.8)
  ae_flag <- rbinom(nv, 1, pmin(ae_prob, 0.9))

  followup_list[[i]] <- data.frame(
    patient_id = pid, visit_month = v,
    cost_drug = round(cost_drug, 2),
    cost_hospitalisation = round(cost_hosp, 2),
    cost_outpatient = round(cost_outpatient, 2),
    utility_score = round(utility_score, 3),
    pro_score = pro_score,
    ae_flag = ae_flag
  )
}

followup <- bind_rows(followup_list)

# Deliberate MAR missingness: sicker patients (higher severity) more likely to
# miss a clinic visit's cost/utility capture. ~12% overall.
sev_lookup <- setNames(severity_num, patient_id)
miss_prob <- 0.06 + 0.06 * sev_lookup[followup$patient_id] / 2  # 6%-12%
is_missing <- runif(nrow(followup)) < miss_prob
followup$utility_score[is_missing] <- NA
followup$cost_drug[is_missing & runif(nrow(followup)) < 0.5] <- NA
followup$cost_hospitalisation[is_missing & runif(nrow(followup)) < 0.5] <- NA

write.csv(followup, file.path(out_dir, "oncotrial_followup.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# 3. OBSERVATIONAL / NON-RANDOMISED EXTENSION (n = 300) — for Ch15
#    Treatment assignment is CONFOUNDED: younger, less comorbid, milder
#    patients are preferentially given "New Treatment" (clinician/access
#    bias) — a classic confounding-by-indication pattern for teaching
#    propensity-score matching / IPTW.
# ---------------------------------------------------------------------------
m <- 300
obs_id <- sprintf("OBS%04d", seq_len(m))
obs_age <- round(pmin(pmax(rnorm(m, mean = 64, sd = 11), 18), 92), 0)
obs_sex <- sample(c("Male", "Female"), m, replace = TRUE, prob = c(0.49, 0.51))
obs_severity <- sample(c("Mild", "Moderate", "Severe"), m, replace = TRUE,
                        prob = c(0.32, 0.43, 0.25))
obs_sev_num <- recode(obs_severity, "Mild" = 0, "Moderate" = 1, "Severe" = 2)
obs_comorbidity <- rpois(m, lambda = 1.6)
obs_site <- sample(sprintf("Site_%d", 1:6), m, replace = TRUE)

# Confounded treatment assignment: logit model favouring younger/milder/less-comorbid patients
logit_tx <- 1.0 - 0.35 * obs_sev_num - 0.020 * (obs_age - 62) - 0.25 * obs_comorbidity
p_tx <- 1 / (1 + exp(-logit_tx))
obs_arm <- ifelse(runif(m) < p_tx, "New Treatment", "Standard of Care")

# True treatment effect is THE SAME HR as the RCT (0.65-ish on the hazard),
# but a naive unadjusted analysis on this cohort will look more favourable
# than that because of the confounding above -- that gap is the whole point
# of the Ch15 exercise (naive vs PS-matched/IPTW estimate).
obs_lin_pred <- 0.35 * (obs_arm == "New Treatment") * (-1) +
                0.30 * obs_sev_num + 0.012 * (obs_age - 62) + 0.10 * obs_comorbidity
obs_scale_w <- 18 * exp(-obs_lin_pred)
obs_event_time_true <- rweibull(m, shape = shape_w, scale = obs_scale_w)
obs_dropout <- rexp(m, rate = 1 / 48)
obs_time <- round(pmin(obs_event_time_true, obs_dropout, admin_censor), 1)
obs_event <- as.integer(obs_event_time_true <= pmin(obs_dropout, admin_censor))

obs_progression_frac <- runif(m, min = 0.35, max = 0.90)
obs_progression_time_true <- obs_event_time_true * obs_progression_frac
obs_time_to_progression <- round(pmin(obs_progression_time_true, obs_dropout, admin_censor), 1)
obs_progression_event <- as.integer(obs_progression_time_true <= pmin(obs_dropout, admin_censor))

observational <- data.frame(
  patient_id = obs_id, arm = obs_arm, age = obs_age, sex = obs_sex,
  baseline_severity = obs_severity, comorbidity_index = obs_comorbidity,
  site = obs_site,
  time_to_progression_months = obs_time_to_progression,
  progression_event_indicator = obs_progression_event,
  time_to_event_months = obs_time, event_indicator = obs_event,
  stringsAsFactors = FALSE
)

write.csv(observational, file.path(out_dir, "oncotrial_observational.csv"), row.names = FALSE)

cat("Done. Files written to:", normalizePath(out_dir), "\n")
cat(" - oncotrial_baseline.csv:      ", nrow(baseline), "rows\n")
cat(" - oncotrial_followup.csv:      ", nrow(followup), "rows\n")
cat(" - oncotrial_observational.csv: ", nrow(observational), "rows\n")
