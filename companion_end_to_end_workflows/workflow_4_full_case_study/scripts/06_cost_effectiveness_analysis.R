# 06_cost_effectiveness_analysis.R — base-case ICER on the calibrated model
suppressPackageStartupMessages(library(dplyr))

discount_c <- as.numeric(settings$value[settings$parameter == "discount_rate_costs"])
discount_q <- as.numeric(settings$value[settings$parameter == "discount_rate_qalys"])
monthly_disc_c <- (1 + discount_c)^(1/12) - 1
monthly_disc_q <- (1 + discount_q)^(1/12) - 1

compute_ce <- function(trace, arm_name) {
  sc <- costs %>% filter(arm == arm_name, state %in% c("Stable","Progressed")) %>%
    select(state, monthly_cost_mean) %>% tibble::deframe()
  su <- utils %>% select(state, utility_mean) %>% tibble::deframe()
  n <- nrow(trace)
  disc_c <- (1 + monthly_disc_c)^-(0:(n-1)); disc_q <- (1 + monthly_disc_q)^-(0:(n-1))
  mc <- trace[,"Stable"]*sc["Stable"] + trace[,"Progressed"]*sc["Progressed"]
  mq <- (trace[,"Stable"]*su["Stable"] + trace[,"Progressed"]*su["Progressed"])/12
  c(cost = sum(mc*disc_c), qaly = sum(mq*disc_q))
}

ce_new <- compute_ce(trace_new_c, "New Treatment")
ce_soc <- compute_ce(trace_soc_c, "Standard of Care")
icer <- unname((ce_new["cost"] - ce_soc["cost"]) / (ce_new["qaly"] - ce_soc["qaly"]))

ce_table <- data.frame(
  arm = c("New Treatment", "Standard of Care", "Incremental"),
  cost = round(c(ce_new["cost"], ce_soc["cost"], ce_new["cost"]-ce_soc["cost"]), 0),
  qalys = round(c(ce_new["qaly"], ce_soc["qaly"], ce_new["qaly"]-ce_soc["qaly"]), 3)
)
cat("Base-case cost-effectiveness:\n")
print(ce_table)
cat("ICER:", round(icer, 0), "per QALY\n")

write.csv(ce_table, "outputs/cost_effectiveness_table.csv", row.names = FALSE)
