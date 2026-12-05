# Extracted from ch10_survival_analysis.typ, lines 673-700
# Section: === Using `IPDfromKM`
# Chapter: 10

library(IPDfromKM)

# Step 1: digitize the curve outside R (e.g. WebPlotDigitizer, Engauge, ScanIt),
# or inside R with IPDfromKM::getpoints() on a PNG image, then pre-process the
# coordinates together with the risk table
preprocessed <- preprocess(
  dat   = digitized_coordinates,   # two columns: time, survival
  trisk = risk_table_times,
  nrisk = risk_table_numbers,
  maxy  = 1                        # 1 if survival is a proportion, 100 if a percentage
)

# Step 2: getIPD() runs the Guyot et al. algorithm to back-calculate
# individual event/censoring times consistent with both the digitized
# curve and the risk table
reconstructed <- getIPD(
  prep    = preprocessed,
  armID   = 1,
  tot.events = NULL
)

ipd_fit <- flexsurv::flexsurvreg(
  survival::Surv(time, status) ~ 1,
  data = reconstructed$IPD,
  dist = "weibull"
)
