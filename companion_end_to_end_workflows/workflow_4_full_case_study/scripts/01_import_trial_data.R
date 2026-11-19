# 01_import_trial_data.R — load CORE-1, run the core trial-level analysis
suppressPackageStartupMessages({ library(dplyr); library(survival) })

baseline <- read.csv("data/oncotrial_baseline.csv")
followup <- read.csv("data/oncotrial_followup.csv")
observational <- read.csv("data/oncotrial_observational.csv")
baseline$baseline_severity <- factor(baseline$baseline_severity, levels = c("Mild","Moderate","Severe"))

cat("Imported CORE-1:", nrow(baseline), "patients,", nrow(followup), "visit-rows,",
    nrow(observational), "observational patients\n")

cox_os <- coxph(Surv(time_to_event_months, event_indicator) ~ arm + baseline_severity + age, data = baseline)
hr_os <- exp(-coef(cox_os)["armStandard of Care"])  # New Treatment vs SoC, as HR<1 = better
names(hr_os) <- NULL

km_os <- survfit(Surv(time_to_event_months, event_indicator) ~ arm, data = baseline)
km_pfs <- survfit(Surv(time_to_progression_months, progression_event_indicator) ~ arm, data = baseline)

cat("Trial-level Cox-adjusted HR (New Treatment vs Standard of Care):", round(hr_os, 3), "\n")
write.csv(as.data.frame(summary(cox_os)$conf.int), "outputs/trial_cox_model.csv")
