# Extracted from ch13_population_adjusted.typ, lines 215-226
# Section: == 13.3 Simulated treatment comparison (STC)
# Chapter: 13

set.seed(1)
n <- 100000
severity <- rbinom(n, 1, 0.5)   # 0 = mild, 1 = severe
treat <- rbinom(n, 1, 0.5)
lp <- -1 + 0.7 * treat + 1.5 * severity  # constant treatment log-odds effect
y <- rbinom(n, 1, plogis(lp))

df <- data.frame(y, treat, severity)
m <- glm(y ~ treat + severity, data = df, family = binomial)
exp(coef(m)["treat"])  # conditional OR, adjusted for severity
