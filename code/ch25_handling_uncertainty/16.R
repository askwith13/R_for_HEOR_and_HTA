# Extracted from ch25_handling_uncertainty.typ, lines 834-844
# Section: === From scenario analysis to model averaging
# Chapter: 25

w_4state <- 0.6
w_3state <- 0.4

nmb_4state <- 4444.10    # book's base case, §25.2
nmb_3state <- 3017.30    # worked in this section

nmb_averaged <- w_4state * nmb_4state + w_3state * nmb_3state
nmb_averaged
# 0.6 * 4444.10 + 0.4 * 3017.30 = 2666.46 + 1206.92 = 3873.38
