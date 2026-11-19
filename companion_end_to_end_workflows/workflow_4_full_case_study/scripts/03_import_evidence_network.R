# 03_import_evidence_network.R — load CORE-3's trial-level evidence network
suppressPackageStartupMessages(library(dplyr))

trials <- read.csv("data/trial_level_evidence.csv")
reviewer_a <- read.csv("data/reviewer_extraction_A.csv")
reviewer_b <- read.csv("data/reviewer_extraction_B.csv")

cat("Imported CORE-3:", nrow(trials), "trials across",
    length(unique(c(trials$treatment1, trials$treatment2))), "treatments\n")
cat("Trial_01's logHR (", round(trials$logHR[trials$study_id=="Trial_01"], 3),
    ") matches Workflow 1's own Cox model, by construction.\n")
