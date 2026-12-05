# Extracted from ch12_itc_nma.typ, lines 547-556
# Section: === Interpreting shrinkage of heterogeneity and inconsistency
# Chapter: 12

# compare DIC and residual deviance between unadjusted and
# regression-adjusted models
summary(results_unadjusted)$DIC
summary(results_regression)$DIC

# compare the heterogeneity SD (sd.d) between the two models
summary(results_unadjusted)$summaries$quantiles["sd.d", "50%"]
summary(results_regression)$summaries$quantiles["sd.d", "50%"]
