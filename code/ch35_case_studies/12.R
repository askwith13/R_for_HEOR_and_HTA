# Extracted from ch35_case_studies.typ, lines 339-344
# Section: === Step (e): structural-uncertainty scenarios
# Chapter: 35

fit_os_ll <- flexsurvreg(Surv(os_time, os_event) ~ 1, data = ipd, dist = "llogis")
shape_ll <- fit_os_ll$res["shape", "est"]; scale_ll <- fit_os_ll$res["scale", "est"]
S_os_ll_comp <- function(t) 1 / (1 + (t / scale_ll)^shape_ll)
S_os_ll_new  <- function(t) (1 + (t / scale_ll)^shape_ll)^(-hr_os_nma)   # HR applied to H(t)
