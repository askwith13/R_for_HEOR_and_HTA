# Extracted from ch10_survival_analysis.typ, lines 638-648
# Section: === Parametric extrapolation of transition-specific hazards with `flexsurv`
# Chapter: 10

library(flexsurv)

transition_fits <- lapply(seq_len(max(tmat, na.rm = TRUE)), function(k) {  # all 5 transitions
  flexsurvreg(
    Surv(Tstart, Tstop, status) ~ 1,
    data = subset(msdat, trans == k),
    dist = "weibull"
  )
})
