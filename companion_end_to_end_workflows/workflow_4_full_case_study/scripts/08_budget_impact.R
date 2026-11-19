# 08_budget_impact.R — 5-year budget impact using CORE-2's uptake schedule
suppressPackageStartupMessages(library(dplyr))

budget_impact_result <- budget %>%
  mutate(
    new_tx_patients = round(eligible_population * new_treatment_uptake_share),
    soc_patients = round(eligible_population * standard_of_care_share),
    annual_new_tx_cost = new_tx_patients * ce_new["cost"],
    annual_soc_cost = soc_patients * ce_soc["cost"]
  )

cat("5-year budget impact:\n")
print(budget_impact_result %>% select(year, eligible_population, new_tx_patients, annual_new_tx_cost))

write.csv(budget_impact_result, "outputs/budget_impact.csv", row.names = FALSE)
