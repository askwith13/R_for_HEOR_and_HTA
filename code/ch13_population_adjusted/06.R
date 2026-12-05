# Extracted from ch13_population_adjusted.typ, lines 232-236
# Section: == 13.3 Simulated treatment comparison (STC)
# Chapter: 13

p1 <- mean(predict(m, newdata = transform(df, treat = 1), type = "response"))
p0 <- mean(predict(m, newdata = transform(df, treat = 0), type = "response"))
(p1 / (1 - p1)) / (p0 / (1 - p0))  # marginal OR
