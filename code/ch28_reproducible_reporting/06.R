# Extracted from ch28_reproducible_reporting.typ, lines 155-166
# Section: == 28.2 Parameterised reports
# Chapter: 28

#| label: calc-nmb

# Scale only the New-regimen drug-acquisition cost, then recompute the
# incremental cost; scaling the whole (negative) increment would make a
# higher price look like a bigger saving.
base_res <- readRDS("results/tb_base_case.rds")   # saved by the model script
inc_cost <- base_res$inc_cost +
  (params$drug_price_multiplier - 1) * base_res$new_drug_cost
inc_qaly <- base_res$inc_qaly                      # 0.0720 in the base case
nmb <- inc_qaly * params$wtp_threshold - inc_cost
