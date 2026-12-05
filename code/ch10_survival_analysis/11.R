# Extracted from ch10_survival_analysis.typ, lines 307-317
# Section: == 10.5 Piecewise and landmark models
# Chapter: 10

tail_data <- subset(tb_followup, time > landmark_time)
tail_data$entry <- landmark_time   # left truncation: only patients alive at the landmark

fit_tail <- flexsurvspline(
  Surv(entry, time, status) ~ 1,
  data = tail_data,
  k = 1,
  scale = "hazard"
)
