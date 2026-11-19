# 04_calibrate_model.R — calibrate CORE-2's transition probabilities
# against CORE-1's real KM-derived survival targets (same logic as
# Workflow 2, consolidated into script form here).
suppressPackageStartupMessages(library(dplyr))

os_targets <- calib_targets %>% filter(endpoint == "OS (overall survival)") %>%
  transmute(month, surv = survival_pct, arm)

calibrate_arm <- function(arm_name, target_month12) {
  objective <- function(mult) {
    t2 <- trans %>% filter(arm == arm_name) %>%
      mutate(monthly_prob_mean = ifelse(to_state == "Dead", pmin(monthly_prob_mean * mult, 0.5), monthly_prob_mean))
    tr <- run_markov(arm_name, t2)
    model_surv <- sum(tr[13, c("Stable","Progressed")]) * 100
    (model_surv - target_month12)^2
  }
  optimize(objective, interval = c(0.5, 5))$minimum
}

target12_new <- os_targets %>% filter(arm == "New Treatment", month == 12) %>% pull(surv)
target12_soc <- os_targets %>% filter(arm == "Standard of Care", month == 12) %>% pull(surv)

mult_new <- calibrate_arm("New Treatment", target12_new)
mult_soc <- calibrate_arm("Standard of Care", target12_soc)

trans_calibrated <- trans %>%
  mutate(monthly_prob_mean = case_when(
    arm == "New Treatment" & to_state == "Dead" ~ pmin(monthly_prob_mean * mult_new, 0.5),
    arm == "Standard of Care" & to_state == "Dead" ~ pmin(monthly_prob_mean * mult_soc, 0.5),
    TRUE ~ monthly_prob_mean
  ))

trace_new_c <- run_markov("New Treatment", trans_calibrated)
trace_soc_c <- run_markov("Standard of Care", trans_calibrated)

cat("Calibration multipliers -- New Treatment:", round(mult_new, 2),
    "| Standard of Care:", round(mult_soc, 2), "\n")
cat("Calibrated month-12 survival -- New Treatment:", round(sum(trace_new_c[13, c("Stable","Progressed")]) * 100, 1),
    "% (target", target12_new, "%) | Standard of Care:",
    round(sum(trace_soc_c[13, c("Stable","Progressed")]) * 100, 1), "% (target", target12_soc, "%)\n")

write.csv(trans_calibrated, "outputs/transition_probabilities_calibrated.csv", row.names = FALSE)
