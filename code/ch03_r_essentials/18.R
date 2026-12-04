# Extracted from ch03_r_essentials.typ, lines 477-481
# Section: == 3.7 Debugging and error handling
# Chapter: 3

run_model(bad_params)
#> Error in compute_variance(params) : variance cannot be negative
traceback()
