# Extracted from ch28_reproducible_reporting.typ, lines 327-337
# Section: === Worked example: an ICER summary table
# Chapter: 28

inc_cost <- -844.14
inc_qaly <- 0.0720
wtp      <- 50000

icer <- inc_cost / inc_qaly          # -844.14 / 0.0720
nmb  <- inc_qaly * wtp - inc_cost    # (0.0720 * 50000) - (-844.14)

icer   # -11724.17
nmb    # 4444.14
