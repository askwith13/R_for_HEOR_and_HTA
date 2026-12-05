# Extracted from ch10_survival_analysis.typ, lines 69-74
# Section: == 10.1 Kaplan-Meier and life tables
# Chapter: 10

library(survminer)

ggsurvplot(fit, data = trial_df, risk.table = TRUE,
           conf.int = TRUE, pval = TRUE)
