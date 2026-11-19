# 05_run_nma.R — network meta-analysis across CORE-3's evidence network
suppressPackageStartupMessages(library(netmeta))

nm <- netmeta(TE = logHR, seTE = se_logHR, treat1 = treatment1, treat2 = treatment2,
              studlab = study_id, data = trials, sm = "HR",
              reference.group = "Standard of Care", small.values = "desirable")

nc <- netconnection(treat1 = treatment1, treat2 = treatment2, studlab = study_id, data = trials)
cat("Network connectivity: ", nc$n.subnets, "network(s),", nc$k, "studies,", nc$n, "treatments\n")

nma_estimates <- data.frame(
  treatment = rownames(nm$TE.random),
  HR_vs_SoC = round(exp(nm$TE.random[, "Standard of Care"]), 3)
)
nma_estimates <- nma_estimates[nma_estimates$treatment != "Standard of Care", ]
cat("\nNMA treatment estimates (HR vs. Standard of Care):\n")
print(nma_estimates)

write.csv(nma_estimates, "outputs/nma_estimates.csv", row.names = FALSE)
nma_hr_new_treatment <- nma_estimates$HR_vs_SoC[nma_estimates$treatment == "New Treatment"]
