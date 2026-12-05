# Extracted from ch28_reproducible_reporting.typ, lines 346-360
# Section: === Worked example: an ICER summary table
# Chapter: 28

library(gt)

icer_table <- data.frame(
  Arm = c("SoC", "New-regimen", "Incremental"),
  Cost = c(3103.93, 2259.79, -844.14),
  QALY = c(6.5525, 6.6245, 0.0720),
  check.names = FALSE
)

gt(icer_table) |>
  fmt_currency(columns = Cost, currency = "USD") |>
  fmt_number(columns = QALY, decimals = 4) |>
  tab_header(title = "TB model: incremental cost-effectiveness results")
