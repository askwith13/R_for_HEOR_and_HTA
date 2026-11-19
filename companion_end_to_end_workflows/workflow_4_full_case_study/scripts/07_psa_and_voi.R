# 07_psa_and_voi.R — probabilistic sensitivity analysis + EVPI
suppressPackageStartupMessages({ library(dplyr); library(ggplot2) })

set.seed(2024)
n_psa <- 1000
psa_results <- vector("list", n_psa)

for (i in seq_len(n_psa)) {
  t_draw <- trans_calibrated %>% rowwise() %>%
    mutate(monthly_prob_mean = pmin(rbeta(1, psa_alpha, psa_beta), 0.5)) %>% ungroup()
  c_draw <- costs %>% rowwise() %>%
    mutate(monthly_cost_mean = ifelse(psa_distribution == "gamma", rgamma(1, psa_shape, scale = psa_scale), monthly_cost_mean)) %>% ungroup()
  u_draw <- utils %>% rowwise() %>%
    mutate(utility_mean = ifelse(psa_distribution == "beta", rbeta(1, psa_alpha, psa_beta), utility_mean)) %>% ungroup()

  tn <- run_markov("New Treatment", t_draw); ts <- run_markov("Standard of Care", t_draw)

  compute_ce_draw <- function(trace, arm_name) {
    sc <- c_draw %>% filter(arm == arm_name, state %in% c("Stable","Progressed")) %>% select(state, monthly_cost_mean) %>% tibble::deframe()
    su <- u_draw %>% select(state, utility_mean) %>% tibble::deframe()
    n <- nrow(trace)
    disc_c <- (1 + monthly_disc_c)^-(0:(n-1)); disc_q <- (1 + monthly_disc_q)^-(0:(n-1))
    mc <- trace[,"Stable"]*sc["Stable"] + trace[,"Progressed"]*sc["Progressed"]
    mq <- (trace[,"Stable"]*su["Stable"] + trace[,"Progressed"]*su["Progressed"])/12
    c(cost = sum(mc*disc_c), qaly = sum(mq*disc_q))
  }
  rn <- compute_ce_draw(tn, "New Treatment"); rs <- compute_ce_draw(ts, "Standard of Care")
  psa_results[[i]] <- data.frame(iter = i, inc_cost = rn["cost"] - rs["cost"], inc_qaly = rn["qaly"] - rs["qaly"])
}
psa_df <- bind_rows(psa_results)
psa_df$icer <- psa_df$inc_cost / psa_df$inc_qaly

cat("PSA (n=1000): mean incremental cost =", round(mean(psa_df$inc_cost),0),
    "| mean incremental QALY =", round(mean(psa_df$inc_qaly),3),
    "| mean ICER =", round(mean(psa_df$icer),0), "\n")

png("outputs/ce_plane.png", width = 800, height = 600)
print(ggplot(psa_df, aes(x = inc_qaly, y = inc_cost)) + geom_point(alpha = 0.3, color = "steelblue") +
  geom_hline(yintercept = 0, linetype = "dashed") + geom_vline(xintercept = 0, linetype = "dashed") +
  labs(x = "Incremental QALYs", y = "Incremental cost", title = "Cost-effectiveness plane") + theme_minimal())
dev.off()

wtp_fixed <- 50000
nb_new_tx <- wtp_fixed * psa_df$inc_qaly - psa_df$inc_cost
evpi <- mean(pmax(nb_new_tx, 0)) - max(0, mean(nb_new_tx))
cat("Per-patient EVPI at WTP=$50,000/QALY:", round(evpi, 2), "\n")

write.csv(psa_df, "outputs/psa_draws.csv", row.names = FALSE)
