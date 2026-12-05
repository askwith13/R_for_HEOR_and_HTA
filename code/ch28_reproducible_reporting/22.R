# Extracted from ch28_reproducible_reporting.typ, lines 547-571
# Section: === Building a checklist-tracking table in R
# Chapter: 28

library(tibble)
library(dplyr)

cheers_checklist <- tribble(
  ~item, ~topic,                                  ~report_section,
  1,     "Title identifies economic evaluation",   "Title page",
  2,     "Structured abstract",                     "Abstract",
  5,     "Study population",                        "Methods - Target population",
  10,    "Discount rate",                           "Methods - Discounting",
  16,    "Rationale and description of model",      "Methods - Markov model structure",
  17,    "Analytics and assumptions",               "Methods - Regression analysis (ch. 16)",
  18,    "Characterising heterogeneity",             "Methods - Subgroup analysis",
  20,    "Characterising uncertainty",               "Methods - PSA / sensitivity analysis",
  22,    "Study parameters",                         "Methods - Evidence synthesis (ch. 11)",
  23,    "Summary of main results",                  "Results - Base-case ICER",
  24,    "Effect of uncertainty",                    "Results - PSA / sensitivity analysis",
  27,    "Source of funding",                        "Declarations"
)

# flag items not yet mapped to any section -- a living to-do list
cheers_checklist %>%
  filter(report_section == "") %>%
  select(item, topic)
