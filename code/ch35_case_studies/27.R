# Extracted from ch35_case_studies.typ, lines 867-895
# Section: === Feeding the estimate into an economic model
# Chapter: 35

# UKPDS 35-style association, applied illustratively (not re-derived from
# UKPDS's own risk-equation coefficients) as a log-linear dose-response:
# each 1-point absolute HbA1c reduction ~ 37% relative risk reduction in
# microvascular complications.
rr_per_full_point <- 0.63
hba1c_effect <- w_est["Estimate"]                # -0.490, the PS-weighted estimate above
rr_sglt2i <- rr_per_full_point ^ abs(hba1c_effect)

baseline_annual_risk <- 0.035     # illustrative baseline annual microvascular-event risk
baseline_10yr_risk   <- 1 - (1 - baseline_annual_risk)^10
sglt2i_annual_risk    <- baseline_annual_risk * rr_sglt2i
sglt2i_10yr_risk      <- 1 - (1 - sglt2i_annual_risk)^10

cost_complication            <- 4200   # one-off cost of a microvascular event
utility_decrement_per_event  <- 0.08   # QALY loss attributable to a complication
drug_cost_annual             <- 620    # SGLT2i add-on, annual
disc_rate         <- 0.03
disc_factor_10yr  <- sum(1 / (1 + disc_rate)^(1:10))

cost_soc    <- baseline_10yr_risk * cost_complication
cost_sglt2i <- sglt2i_10yr_risk * cost_complication + drug_cost_annual * disc_factor_10yr
qaly_loss_soc    <- baseline_10yr_risk * utility_decrement_per_event
qaly_loss_sglt2i <- sglt2i_10yr_risk * utility_decrement_per_event

inc_cost <- cost_sglt2i - cost_soc
inc_qaly <- qaly_loss_soc - qaly_loss_sglt2i   # positive = SGLT2i averts QALY loss
icer     <- inc_cost / inc_qaly
