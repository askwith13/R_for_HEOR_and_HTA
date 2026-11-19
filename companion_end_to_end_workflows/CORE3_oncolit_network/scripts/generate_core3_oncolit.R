#!/usr/bin/env Rscript
# ============================================================================
# CORE-3: "oncolit_network" — study-level evidence network
# R for HEOR and HTA — minimal companion dataset plan
#
# A connected network of 10 fictitious trials across 4 treatments:
#   A = New Treatment   (CORE-1/CORE-2's own treatment)
#   B = Standard of Care (CORE-1/CORE-2's own comparator; NMA reference)
#   C = Comparator B    (a third-party active comparator)
#   D = Comparator C    (a fourth treatment, worse than B)
#
# Trial_01 IS CORE-1's own RCT -- its logHR/SE are read directly from
# CORE-1's actual Cox model fit (not re-simulated), so CORE-1 and CORE-3
# are perfectly consistent with each other. All other trials are
# independently generated around a single internally-consistent "true"
# network effect (vs. B) plus between-study heterogeneity, exactly like
# a textbook NMA teaching dataset.
#
# Produces:
#   1. trial_level_evidence.csv   — contrast-level NMA/MA input, 10 trials
#   2. reviewer_extraction_A.csv  — Ch6 dual-extraction QA exercise
#   3. reviewer_extraction_B.csv  — independently perturbed vs. A
# ============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(survival)
})

set.seed(20240503)
out_dir <- normalizePath(file.path(dirname(sub("--file=", "", grep("--file=", commandArgs(trailingOnly = FALSE), value = TRUE)[1])), "..", "data"), mustWork = FALSE)
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------------------
# Trial_01 = CORE-1's own RCT. Pull its REAL logHR/SE from the Cox model,
# so CORE-3 is perfectly consistent with CORE-1 rather than re-simulated.
# ---------------------------------------------------------------------------
core1_path <- normalizePath(file.path(out_dir, "..", "..", "CORE1_oncotrial_dataset", "data", "oncotrial_baseline.csv"), mustWork = FALSE)
if (!file.exists(core1_path)) stop("CORE-1's oncotrial_baseline.csv not found at ", core1_path, " -- run CORE-1's generator first.")
b <- read.csv(core1_path)
cox1 <- coxph(Surv(time_to_event_months, event_indicator) ~ arm, data = b)
# coxph's reference level is alphabetical by default ("New Treatment" first);
# coef is for "Standard of Care" vs "New Treatment" -- flip sign so our
# convention below (logHR always A-vs-B direction, A=New Treatment better) holds.
trial01_logHR <- -as.numeric(coef(cox1))
trial01_se    <- as.numeric(sqrt(vcov(cox1)))
trial01_n1 <- sum(b$arm == "New Treatment")
trial01_n2 <- sum(b$arm == "Standard of Care")
trial01_events1 <- sum(b$arm == "New Treatment" & b$event_indicator == 1)
trial01_events2 <- sum(b$arm == "Standard of Care" & b$event_indicator == 1)

# ---------------------------------------------------------------------------
# Network "true" effects vs. B (Standard of Care), on the log-HR scale.
# A < 0 (better than B), C close to B, D worse than B. Any pairwise trial's
# expected logHR = true_trt1 - true_trt2, plus heterogeneity + sampling noise.
# ---------------------------------------------------------------------------
true_effect <- c(A = log(0.60), B = 0, C = log(0.92), D = log(1.25))
tau <- 0.10  # between-study heterogeneity SD on the log-HR scale

make_trial <- function(id, name, year, trt1, trt2, n1, n2, events_rate1_per_month = 0.05) {
  true_logHR <- true_effect[trt1] - true_effect[trt2]
  observed_logHR <- true_logHR + rnorm(1, 0, tau)
  total_events <- round((n1 + n2) * runif(1, 0.55, 0.85))  # most trials are fairly mature
  se <- sqrt(4 / total_events)
  events1 <- round(total_events * (n1 / (n1 + n2)) * exp(observed_logHR * 0.3))
  events2 <- total_events - events1
  events1 <- max(5, min(n1, events1))
  events2 <- max(5, min(n2, events2))
  data.frame(
    study_id = id, study_name = name, year = year,
    treatment1 = trt1, treatment2 = trt2, n1 = n1, n2 = n2,
    events1 = events1, events2 = events2,
    logHR = round(observed_logHR, 4), se_logHR = round(se, 4),
    is_ipd_available = FALSE
  )
}

treat_label <- c(A = "New Treatment", B = "Standard of Care", C = "Comparator 1", D = "Comparator 2")

trials <- bind_rows(
  data.frame(
    study_id = "Trial_01", study_name = "CONDITION-X-001 (this book's IPD trial)",
    year = 2022, treatment1 = "New Treatment", treatment2 = "Standard of Care",
    n1 = trial01_n1, n2 = trial01_n2, events1 = trial01_events1, events2 = trial01_events2,
    logHR = round(trial01_logHR, 4), se_logHR = round(trial01_se, 4), is_ipd_available = TRUE
  ),
  make_trial("Trial_02", "CONDITION-X-002",  2019, "A", "B", 180, 175),
  make_trial("Trial_03", "COMPARE-BC-1",     2017, "B", "C", 150, 150),
  make_trial("Trial_04", "COMPARE-BC-2",     2020, "B", "C", 220, 210),
  make_trial("Trial_05", "COMPARE-CD-1",     2018, "C", "D", 130, 128),
  make_trial("Trial_06", "CONDITION-X-ACx",  2021, "A", "C", 160, 158),
  make_trial("Trial_07", "COMPARE-BD-1",     2016, "B", "D", 140, 135),
  make_trial("Trial_08", "CONDITION-X-OLD",  2014, "A", "B",  95,  90),
  make_trial("Trial_09", "COMPARE-CD-2",     2022, "C", "D", 175, 170),
  make_trial("Trial_10", "CONDITION-X-ADx",  2023, "A", "D", 145, 140)
)

# Relabel single-letter codes to full treatment names for rows 2-10
trials <- trials %>%
  mutate(
    treatment1 = ifelse(treatment1 %in% names(treat_label), treat_label[treatment1], treatment1),
    treatment2 = ifelse(treatment2 %in% names(treat_label), treat_label[treatment2], treatment2)
  )

write.csv(trials, file.path(out_dir, "trial_level_evidence.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# Ch6 dual-extraction QA exercise: two reviewers independently extract a
# literature summary table from the same (fictitious) set of papers. Each
# gets a handful of realistic, independent slip-ups.
# ---------------------------------------------------------------------------
lit_summary <- trials %>%
  transmute(
    study_id, study_name, year,
    comparison = paste(treatment1, "vs", treatment2),
    total_n = n1 + n2,
    reported_logHR = logHR,
    reported_se = se_logHR
  )

reviewer_a <- lit_summary
reviewer_b <- lit_summary

# Reviewer A: mistypes one sample size, misses one SE value.
reviewer_a$total_n[3] <- reviewer_a$total_n[3] + 50   # typo
reviewer_a$reported_se[7] <- NA                        # missed during extraction

# Reviewer B: rounds logHR to 2dp (minor precision drift), mislabels one year,
# and swaps comparison direction wording for one row (same meaning, different text).
reviewer_b$reported_logHR <- round(reviewer_b$reported_logHR, 2)
reviewer_b$year[5] <- reviewer_b$year[5] + 1
reviewer_b$comparison[9] <- paste(trials$treatment2[9], "vs", trials$treatment1[9])

write.csv(reviewer_a, file.path(out_dir, "reviewer_extraction_A.csv"), row.names = FALSE)
write.csv(reviewer_b, file.path(out_dir, "reviewer_extraction_B.csv"), row.names = FALSE)

cat("Done. Files written to:", normalizePath(out_dir), "\n")
cat(" - trial_level_evidence.csv:   ", nrow(trials), "trials\n")
cat(" - reviewer_extraction_A.csv / reviewer_extraction_B.csv:", nrow(reviewer_a), "rows each, with deliberate discrepancies\n")
cat("\nTrial_01 logHR/SE pulled directly from CORE-1's Cox model: logHR =", round(trial01_logHR,4), ", SE =", round(trial01_se,4), "\n")
