# Extracted from ch21_microsimulation.typ, lines 228-239
# Section: == 21.6 Using `hesim` for individual-level models
# Chapter: 21

# tb_params (a hesim parameter object or fitted multi-state model), tmat (the
# trans_mat), utility_tbl and cost_tbl (stateval_tbl objects) are assumed to be
# defined already; they are not built in this sketch.
trans_model <- create_IndivCtstmTrans(
  object     = tb_params,
  input_data = input_data,
  trans_mat  = tmat,
  clock      = "reset",
  start_age  = input_data$age
)
