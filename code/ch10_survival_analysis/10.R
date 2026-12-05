# Extracted from ch10_survival_analysis.typ, lines 286-303
# Section: == 10.5 Piecewise and landmark models
# Chapter: 10

library(survival)
library(flexsurv)

landmark_time <- 12  # months; end of the active-treatment phase (as in the figure above)

fit_pw <- survival::survSplit(
  Surv(time, status) ~ .,
  data = tb_followup,
  cut = landmark_time,
  episode = "period"
)

fit_pw_exp <- survival::coxph(
  Surv(tstart, time, status) ~ strata(period),
  data = fit_pw
)
