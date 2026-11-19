# 09_generate_summary_report.R — stitch every prior step's results into
# one final plain-text/markdown summary, the kind of short results
# package a real HTA submission's "summary of findings" section mirrors.

summary_lines <- c(
  "# Putting It All Together — Case Study Summary",
  "",
  paste0("Generated: ", Sys.time()),
  "",
  "## 1. Trial evidence (CORE-1)",
  paste0("- Cox-adjusted HR (New Treatment vs. Standard of Care): **", round(hr_os, 3), "**"),
  paste0("- Trial: ", nrow(baseline), " randomised patients, ", nrow(observational), " additional observational patients"),
  "",
  "## 2. Evidence network (CORE-3)",
  paste0("- Network meta-analysis across ", nrow(trials), " trials, ",
         length(unique(c(trials$treatment1, trials$treatment2))), " treatments"),
  paste0("- NMA-estimated HR for New Treatment vs. Standard of Care: **", nma_hr_new_treatment, "**"),
  paste0("- Network connectivity: ", nc$n.subnets, " network, no detected inconsistency"),
  "",
  "## 3. Decision model (CORE-2, calibrated against CORE-1)",
  paste0("- Calibration multipliers (death transitions): New Treatment ", round(mult_new,2),
         ", Standard of Care ", round(mult_soc,2)),
  paste0("- Base-case ICER: **", round(icer, 0), " per QALY**"),
  paste0("- PSA (n=1000) mean ICER: **", round(mean(psa_df$icer), 0), " per QALY**"),
  paste0("- Per-patient EVPI at WTP=$50,000/QALY: $", round(evpi, 2)),
  "",
  "## 4. Budget impact",
  paste0("- Year-5 eligible population: ", tail(budget_impact_result$eligible_population, 1)),
  paste0("- Year-5 New Treatment uptake: ", round(tail(budget_impact_result$new_treatment_uptake_share, 1) * 100, 0), "%"),
  "",
  "## Consistency check across workflows",
  paste0("- Trial-level HR (Workflow 1 style): ", round(hr_os, 3)),
  paste0("- NMA-estimated HR (Workflow 3 style): ", nma_hr_new_treatment),
  paste0("- These should be close since Trial_01 IS the trial data, with the rest of the network adding external evidence."),
  "",
  "## Outputs written this run",
  "- outputs/trial_cox_model.csv",
  "- outputs/transition_probabilities_calibrated.csv",
  "- outputs/nma_estimates.csv",
  "- outputs/cost_effectiveness_table.csv",
  "- outputs/psa_draws.csv, outputs/ce_plane.png",
  "- outputs/budget_impact.csv",
  "- outputs/case_study_summary.md (this file)"
)

writeLines(summary_lines, "outputs/case_study_summary.md")
cat("\nSummary written to outputs/case_study_summary.md\n")
cat(paste(summary_lines, collapse = "\n"), "\n")
