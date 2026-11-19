# Generates static figures for Chapter 36 ("Putting It All Together")
# from the SAME underlying data as the companion Quarto workflows --
# not re-simulated, just re-plotted for inclusion in the Typst book.
suppressPackageStartupMessages({
  library(dplyr); library(ggplot2); library(survival); library(netmeta)
})

base_dir <- "/home/aswath/Putting_It_All_Together"
img_dir <- "/home/aswath/R_for_HEOR_and_HTA/typst_project/images/r_generated"

# ---- Figure 1: KM curves (PFS + OS), from Workflow 1's data ----
baseline <- read.csv(file.path(base_dir, "workflow_1_trial_analysis/data/oncotrial_baseline.csv"))
km_os <- survfit(Surv(time_to_event_months, event_indicator) ~ arm, data = baseline)
km_pfs <- survfit(Surv(time_to_progression_months, progression_event_indicator) ~ arm, data = baseline)
km_df <- rbind(
  data.frame(time = km_os$time, surv = km_os$surv, arm = rep(names(km_os$strata), km_os$strata), endpoint = "OS"),
  data.frame(time = km_pfs$time, surv = km_pfs$surv, arm = rep(names(km_pfs$strata), km_pfs$strata), endpoint = "PFS")
)
km_df$arm <- sub("^arm=", "", km_df$arm)

p1 <- ggplot(km_df, aes(x = time, y = surv, color = arm)) +
  geom_step(linewidth = 1) + facet_wrap(~endpoint) +
  labs(x = "Months", y = "Survival probability", color = "Arm") +
  theme_minimal(base_size = 13)
ggsave(file.path(img_dir, "ch36_km_curves.png"), p1, width = 8, height = 4.2, dpi = 150)

# ---- Figure 2: CE plane + CEAC, from Workflow 2's/4's PSA draws ----
psa_path <- "/home/aswath/Putting_It_All_Together/workflow_4_full_case_study/outputs/psa_draws.csv"
psa_df <- read.csv(psa_path)

p2a <- ggplot(psa_df, aes(x = inc_qaly, y = inc_cost)) +
  geom_point(alpha = 0.3, color = "steelblue") +
  geom_hline(yintercept = 0, linetype = "dashed") + geom_vline(xintercept = 0, linetype = "dashed") +
  labs(x = "Incremental QALYs", y = "Incremental cost", title = "Cost-effectiveness plane") +
  theme_minimal(base_size = 12)

wtp_range <- seq(0, 100000, by = 2000)
ceac <- sapply(wtp_range, function(wtp) mean(wtp * psa_df$inc_qaly - psa_df$inc_cost > 0))
ceac_df <- data.frame(wtp = wtp_range, prob_ce = ceac)
p2b <- ggplot(ceac_df, aes(x = wtp, y = prob_ce)) +
  geom_line(linewidth = 1, color = "darkgreen") +
  labs(x = "WTP threshold ($/QALY)", y = "Probability cost-effective", title = "CEAC") +
  theme_minimal(base_size = 12)

library(gridExtra)
p2 <- arrangeGrob(p2a, p2b, ncol = 2)
ggsave(file.path(img_dir, "ch36_ce_plane_ceac.png"), p2, width = 9.5, height = 4.2, dpi = 150)

# ---- Figure 3: NMA network diagram, from Workflow 3's/4's evidence ----
trials <- read.csv(file.path(base_dir, "workflow_3_evidence_synthesis/data/trial_level_evidence.csv"))
nm <- netmeta(TE = logHR, seTE = se_logHR, treat1 = treatment1, treat2 = treatment2,
              studlab = study_id, data = trials, sm = "HR",
              reference.group = "Standard of Care", small.values = "desirable")

png(file.path(img_dir, "ch36_nma_network.png"), width = 900, height = 750, res = 150)
netgraph(nm, plastic = FALSE, thickness = "number.of.studies",
         points = TRUE, col.points = "steelblue", cex.points = 3)
dev.off()

# ---- Figure 4: calibration before/after, from Workflow 2's/4's data ----
calib_targets <- read.csv(file.path(base_dir, "workflow_2_decision_model/data/calibration_targets.csv"))
trans <- read.csv(file.path(base_dir, "workflow_2_decision_model/data/transition_probabilities.csv"))
trans_cal <- read.csv(file.path(base_dir, "workflow_4_full_case_study/outputs/transition_probabilities_calibrated.csv"))

run_markov <- function(arm_name, trans_df, n_cycles = 36) {
  P <- matrix(0, 3, 3, dimnames = list(c("Stable","Progressed","Dead"), c("Stable","Progressed","Dead")))
  sub <- trans_df %>% filter(arm == arm_name)
  for (i in 1:nrow(sub)) P[sub$from_state[i], sub$to_state[i]] <- sub$monthly_prob_mean[i]
  diag(P) <- 1 - rowSums(P); P["Dead","Dead"] <- 1
  state <- c(Stable = 1, Progressed = 0, Dead = 0)
  trace <- matrix(NA, n_cycles + 1, 3, dimnames = list(NULL, names(state)))
  trace[1, ] <- state
  for (t in 1:n_cycles) { state <- as.numeric(state %*% P); trace[t + 1, ] <- state }
  trace
}

os_targets <- calib_targets %>% filter(endpoint == "OS (overall survival)") %>% transmute(month, surv = survival_pct, arm)
naive_df <- bind_rows(lapply(c("New Treatment","Standard of Care"), function(a) {
  tr <- run_markov(a, trans)
  data.frame(month = 0:36, surv = rowSums(tr[, c("Stable","Progressed")]) * 100, arm = a, source = "Naive model (before calibration)")
}))
cal_df <- bind_rows(lapply(c("New Treatment","Standard of Care"), function(a) {
  tr <- run_markov(a, trans_cal)
  data.frame(month = 0:36, surv = rowSums(tr[, c("Stable","Progressed")]) * 100, arm = a, source = "Calibrated model")
}))
obs_df <- os_targets %>% mutate(source = "CORE-1 (observed trial data)")

p4 <- ggplot(bind_rows(naive_df, cal_df, obs_df), aes(x = month, y = surv, color = source, linetype = source)) +
  geom_line(linewidth = 1) + facet_wrap(~arm) +
  labs(x = "Month", y = "% surviving", color = NULL, linetype = NULL) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave(file.path(img_dir, "ch36_calibration.png"), p4, width = 9, height = 4.5, dpi = 150)

cat("All 4 figures written to", img_dir, "\n")
