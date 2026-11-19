#!/usr/bin/env Rscript
# ============================================================================
# Workflow 4 — "Putting It All Together": the full case study
# R for HEOR and HTA — companion end-to-end workflows
#
# Unlike Workflows 1-3 (Quarto notebooks), this workflow is a SEQUENCE OF
# PLAIN R SCRIPTS, run in order from this single master file -- the other
# project structure a real analysis folder commonly takes (numbered
# scripts + a run-all entry point, per the reproducibility conventions
# discussed for agency submissions: a self-contained, independently
# re-runnable project, not just a rendered report).
#
# Run this file from the workflow_4_full_case_study/ directory:
#   Rscript run_all.R
#
# Each numbered script in scripts/ is sourced in order into THIS SAME
# environment, so later scripts can use variables/data frames created by
# earlier ones -- exactly like one long script split into readable
# stages. All outputs (tables, plots, the final summary) land in
# outputs/.
# ============================================================================

cat("================================================================\n")
cat(" R for HEOR and HTA -- Workflow 4: Putting It All Together\n")
cat("================================================================\n\n")

script_dir <- "scripts"
dir.create("outputs", showWarnings = FALSE)

steps <- c(
  "01_import_trial_data.R",
  "02_import_model_inputs.R",
  "03_import_evidence_network.R",
  "04_calibrate_model.R",
  "05_run_nma.R",
  "06_cost_effectiveness_analysis.R",
  "07_psa_and_voi.R",
  "08_budget_impact.R",
  "09_generate_summary_report.R"
)

for (s in steps) {
  cat("\n---- Running:", s, "----\n")
  source(file.path(script_dir, s), local = .GlobalEnv)
}

cat("\n================================================================\n")
cat(" Done. All outputs written to outputs/\n")
cat(" Final summary: outputs/case_study_summary.md\n")
cat("================================================================\n")
