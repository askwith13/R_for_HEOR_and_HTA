# Extracted from ch20_partitioned_survival.typ, lines 96-111
# Section: == 20.4 Modelling with `hesim`, `flexsurv` and custom code
# Chapter: 20

# fit_pfs, fit_os are flexsurvreg objects (Section 20.2)
psm_occupancy <- function(fit_pfs, fit_os, times) {
  s_pfs <- summary(fit_pfs, t = times, type = "survival")[[1]]$est
  s_os  <- summary(fit_os,  t = times, type = "survival")[[1]]$est
  p_progressed <- s_os - s_pfs
  # Do not floor at 0: a negative value is a curve crossing (see 20.1, 20.5)
  stopifnot("OS and PFS curves cross: p_progressed < 0" = min(p_progressed) >= -1e-12)
  data.frame(
    time         = times,
    p_pfs        = s_pfs,
    p_dead       = 1 - s_os,
    p_progressed = p_progressed
  )
}
