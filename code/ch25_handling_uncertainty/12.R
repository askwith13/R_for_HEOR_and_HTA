# Extracted from ch25_handling_uncertainty.typ, lines 625-655
# Section: == 25.5 Visualising uncertainty: CE plane, CEAC, CEAF, NMB distributions
# Chapter: 25

# Illustrative 3-strategy CEAF: SoC is the reference (zero increments); New uses the PSA
# draws above; "NewB" is a HYPOTHETICAL third strategy: 1.5x New's QALY gain, costing
# about $1,500 more, plus independent noise
set.seed(2024)
psa_wide <- data.frame(
  delta_cost_SoC  = 0,                           delta_qaly_SoC  = 0,
  delta_cost_New  = psa_df$delta_cost,           delta_qaly_New  = psa_df$delta_qaly,
  delta_cost_NewB = psa_df$delta_cost + 1500 + rnorm(n_psa, 0, 150),
  delta_qaly_NewB = 1.5 * psa_df$delta_qaly + rnorm(n_psa, 0, 0.01))
strategies <- c("SoC", "New", "NewB")

ceaf_long <- do.call(rbind, lapply(wtp_grid, function(k) {
  # net monetary benefit of every strategy in every draw (rows = draws)
  nmb <- sapply(strategies, function(s)
    k * psa_wide[[paste0("delta_qaly_", s)]] - psa_wide[[paste0("delta_cost_", s)]])
  best      <- strategies[max.col(nmb, ties.method = "first")]       # winner of each draw
  prob_best <- sapply(strategies, function(s) mean(best == s))       # share of draws won
  frontier  <- strategies[which.max(colMeans(nmb))]                  # highest EXPECTED NMB
  data.frame(wtp = k, strategy = strategies, prob_best = prob_best,
             is_frontier = strategies == frontier)
}))

ggplot(ceaf_long, aes(x = wtp, y = prob_best, colour = strategy)) +
  geom_line(alpha = 0.3) +                                   # each strategy's own CEAC, faint
  geom_line(data = subset(ceaf_long, is_frontier),
            aes(group = 1), colour = "black", linewidth = 1.2) +  # the frontier itself, bold
  labs(x = "Willingness-to-pay threshold ($/QALY)", y = "Probability most cost-effective",
       title = "Cost-effectiveness acceptability frontier (CEAF)") +
  theme_minimal()
