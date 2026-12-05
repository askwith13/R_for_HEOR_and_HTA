# Extracted from ch28_reproducible_reporting.typ, lines 174-178
# Section: === Rendering a single parameterised report
# Chapter: 28

quarto render tb_report.qmd \
  --execute-params params.yml \
  --output tb_report_resistant_subgroup.html
