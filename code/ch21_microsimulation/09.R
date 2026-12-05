# Extracted from ch21_microsimulation.typ, lines 279-344
# Section: == 21.7 Worked example: a screening programme
# Chapter: 21

set.seed(2024)
N      <- 1000                       # illustrative N, not power-calculated
cycles <- 20                         # 20 annual cycles

# Per-patient baseline risk of progressing to active TB, sampled once
baseline_risk <- rbeta(N, 2, 40)     # mean approx 0.048 per cycle

# Shared random draws, reused identically across both strategies (CRN)
u_progress <- matrix(runif(N * cycles), nrow = N)   # progression draws
u_present  <- matrix(runif(N * cycles), nrow = N)   # self-presentation draws
u_screen   <- matrix(runif(N * cycles), nrow = N)   # screening-detection draws

run_arm <- function(screening = FALSE) {
  state         <- rep("Healthy", N)
  time_in_state <- rep(0L, N)
  ever_undetected <- rep(FALSE, N)
  detected_early  <- rep(FALSE, N)   # detected (either route) within 2 years of onset
  by_self   <- rep(FALSE, N)
  by_screen <- rep(FALSE, N)

  for (t in 1:cycles) {
    undetected <- state == "Undetected TB"

    # Progression: Healthy -> Undetected TB
    newly_undetected <- state == "Healthy" & u_progress[, t] < baseline_risk
    state[newly_undetected] <- "Undetected TB"
    ever_undetected[newly_undetected] <- TRUE
    time_in_state[newly_undetected] <- 0L

    # Self-presentation (both arms): constant 15% chance per cycle
    self_detect <- undetected & u_present[, t] < 0.15

    # Screening (screening arm only): sensitivity rises with time-in-state,
    # capturing the history-dependence this chapter exists to model
    screen_detect <- rep(FALSE, N)
    if (screening) {
      sens <- pmin(0.1 + 0.08 * time_in_state, 0.8)
      screen_detect <- undetected & !self_detect & u_screen[, t] < sens
    }

    detected <- self_detect | screen_detect
    detected_early[detected & time_in_state < 2] <- TRUE   # both arms
    by_self[self_detect]     <- TRUE
    by_screen[screen_detect] <- TRUE
    state[detected] <- "Detected"
    time_in_state[undetected & !detected] <-
      time_in_state[undetected & !detected] + 1L
  }
  list(state = state, ever_undetected = ever_undetected,
       detected_early = detected_early, by_self = by_self, by_screen = by_screen)
}

result_noscreen <- run_arm(screening = FALSE)
result_screen   <- run_arm(screening = TRUE)

tally <- function(r) c(
  ever_undetected = sum(r$ever_undetected),
  by_self         = sum(r$by_self),
  by_screen       = sum(r$by_screen),
  total_detected  = sum(r$state == "Detected"),
  detected_early  = sum(r$detected_early),
  still_undetected = sum(r$state == "Undetected TB")
)
rbind(no_screening = tally(result_noscreen), screening = tally(result_screen))
