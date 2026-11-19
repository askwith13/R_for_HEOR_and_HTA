# Putting It All Together — Case Study Summary

Generated: 2026-11-19 15:28:58.556611

## 1. Trial evidence (CORE-1)
- Cox-adjusted HR (New Treatment vs. Standard of Care): **0.589**
- Trial: 400 randomised patients, 300 additional observational patients

## 2. Evidence network (CORE-3)
- Network meta-analysis across 10 trials, 4 treatments
- NMA-estimated HR for New Treatment vs. Standard of Care: **0.618**
- Network connectivity: 1 network, no detected inconsistency

## 3. Decision model (CORE-2, calibrated against CORE-1)
- Calibration multipliers (death transitions): New Treatment 3.05, Standard of Care 3.47
- Base-case ICER: **61847 per QALY**
- PSA (n=1000) mean ICER: **95309 per QALY**
- Per-patient EVPI at WTP=$50,000/QALY: $203.45

## 4. Budget impact
- Year-5 eligible population: 12989
- Year-5 New Treatment uptake: 48%

## Consistency check across workflows
- Trial-level HR (Workflow 1 style): 0.589
- NMA-estimated HR (Workflow 3 style): 0.618
- These should be close since Trial_01 IS the trial data, with the rest of the network adding external evidence.

## Outputs written this run
- outputs/trial_cox_model.csv
- outputs/transition_probabilities_calibrated.csv
- outputs/nma_estimates.csv
- outputs/cost_effectiveness_table.csv
- outputs/psa_draws.csv, outputs/ce_plane.png
- outputs/budget_impact.csv
- outputs/case_study_summary.md (this file)
