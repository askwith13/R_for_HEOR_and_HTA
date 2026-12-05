# Extracted from ch11_meta_analysis.typ, lines 284-298
# Section: == 11.6 Diagnostic test accuracy meta-analysis
# Chapter: 11

library(mada)

# dat has TP, FN, FP, TN counts for each study against the reference standard
fit <- reitsma(dat)        # dat needs columns named TP, FN, FP, TN
summary(fit)

# descriptive diagnostic stats (sens, spec, likelihood ratios) per study
desc <- madad(dat)
print(desc)

# SROC curve with confidence and prediction regions
plot(fit)                                  # SROC curve (Rutter-Gatsonis type by default)
points(fpr(dat), sens(dat), pch = 2)       # study-level points: sens() and fpr() take the count data frame
