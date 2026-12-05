# Extracted from ch25_handling_uncertainty.typ, lines 277-304
# Section: === Constructing the tornado diagram
# Chapter: 25

library(ggplot2)
library(dplyr)

owsa_results <- tibble::tribble(
  ~parameter,                              ~low,  ~high,
  "New-regimen cure probability",          2071,   6327,
  "p(Fail -> Death), shared",              3826,   4984,
  "Annual discount rate",                  4775,   4224,   # note: low bound gives HIGHER NMB here
  "New-regimen cost per cycle",            4858,   4031,
  "On-treatment utility, shared",          4605,   4284
) %>%
  mutate(
    swing = abs(high - low),
    parameter = forcats::fct_reorder(parameter, swing)   # sort by swing for the funnel shape
  )

base_nmb <- 4444

ggplot(owsa_results, aes(y = parameter)) +
  geom_segment(aes(x = pmin(low, high), xend = pmax(low, high), yend = parameter),
               linewidth = 8, colour = "#4477AA") +
  geom_vline(xintercept = base_nmb, linetype = "dashed", colour = "grey30") +
  labs(x = "Incremental net monetary benefit ($, λ = $50,000/QALY)",
       y = NULL,
       title = "Tornado diagram: one-way sensitivity analysis, New TB regimen vs SoC") +
  theme_minimal()
