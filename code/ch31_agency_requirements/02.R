# Extracted from ch31_agency_requirements.typ, lines 179-210
# Section: == 31.6 Responding to technical engagement and evidence review group critiques with R
# Chapter: 31

# Base-case PSA/ICER run (original discount rate, e.g. 3.5%)
# run_tb_model() stands for the TB Markov PSA function built
# across Chapters 17-27 (packaged as in Chapter 30, which uses
# run_markov_model() as its example) -- illustrative, not
# redefined here. Discounting is passed through disc_costs and
# disc_qalys only, so there is a single discount interface.
base_case <- run_tb_model(
  n_sim      = 10000,
  disc_costs = 0.035,
  disc_qalys = 0.035
)
# The base case is dominant (incr_cost = -844.14, incr_qaly = 0.0720),
# so report dominance and incremental NMB (about $4,444 at $50,000/QALY)
# rather than a ratio: a negative ICER here is not interpretable (Ch. 28).

# ERG technical-engagement request: "please rerun at 6% discounting"
erg_scenario <- run_tb_model(
  n_sim      = 10000,
  disc_costs = 0.06,
  disc_qalys = 0.06
)

# Compare incremental results (dominance status, incremental NMB, and the
# ICER only if a scenario is no longer dominant) and re-render the Quarto
# evidence report (Ch.28)
# with the new scenario slotted in as an additional results section
quarto::quarto_render(
  "tb_model_report.qmd",
  execute_params = list(scenario = "erg_discount_6pct")
)
