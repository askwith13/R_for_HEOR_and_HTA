# Putting It All Together — End-to-End Companion Workflows

Companion to **Chapter 36 ("Putting It All Together")** of *R for HEOR
and HTA*. Built on 3 reusable synthetic datasets (CORE-1/2/3 — see each
folder's own `docs/data_dictionary.md`), threaded through 4 runnable
workflows. No real patient/trial/registry data anywhere — all
synthetic, reproducible via fixed `set.seed()` values.

## Structure

**The 3 core datasets** (each a self-contained generator + data +
dictionary):
- **`CORE1_oncotrial_dataset/`** — a 400-patient fictitious RCT (plus a
  300-patient confounded observational extension): baseline
  covariates, longitudinal costs/utilities/PROs with realistic
  missingness, PFS and OS time-to-event endpoints.
- **`CORE2_oncomodel_dataset/`** — a 3-state (Stable/Progressed/Dead)
  decision-model parameter set: transition probabilities, costs,
  utilities, PSA distributions, a 5-year budget-impact uptake
  schedule, and KM-derived calibration targets computed from CORE-1.
- **`CORE3_oncolit_network/`** — a connected 10-trial, 4-treatment
  evidence network, including two independently-perturbed literature
  extraction copies for a dual-extraction QA exercise. Trial_01's
  effect estimate is pulled directly from CORE-1's own Cox model fit.

**The 4 workflows**, each with its own `data/` (copied in, not
symlinked — runs standalone with no external path dependency):

- **`workflow_1_trial_analysis/`** — Quarto notebook (`.qmd`). Import →
  missingness/MAR diagnostics + multiple imputation (Ch7) → baseline
  table → KM/Cox survival on PFS+OS (Ch10) → costs & utilities (Ch8/9)
  → regression (Ch16) → propensity-score-matched causal inference on
  the observational cohort (Ch15).
- **`workflow_2_decision_model/`** — Quarto notebook. Import CORE-2's
  parameter set → validate PSA parameters → base-case Markov model →
  **calibrate against Workflow 1's real KM curve** (Ch27) → ICER →
  1,000-draw PSA, cost-effectiveness plane, CEAC (Ch25) → EVPI (Ch26)
  → budget impact (Ch23).
- **`workflow_3_evidence_synthesis/`** — Quarto notebook. Import the
  10-trial network → `waldo`-diff dual-extraction QA (Ch6) → pairwise
  meta-analysis on the 3 direct trials (Ch11) → full network
  meta-analysis via `netmeta` (Ch12) → note on the IPD/aggregate
  structure for population-adjustment methods (Ch13).
- **`workflow_4_full_case_study/`** — **plain R scripts**, not Quarto.
  `run_all.R` sources 9 numbered scripts in `scripts/` in sequence
  (import trial data → import model inputs → import evidence network →
  calibrate → run NMA → cost-effectiveness → PSA/VOI → budget impact →
  generate summary), writing every table/plot/summary to `outputs/`.
  Run with: `Rscript run_all.R` from inside this folder.

## Why plain scripts for Workflow 4 but Quarto for 1-3

Workflows 1-3 are meant to be *read* — a narrative notebook with
explanations next to live-executed code and inline results, each one
self-contained to its own core dataset. Workflow 4 is meant to be
*run* — a single command (`Rscript run_all.R`) that regenerates the
full results package from scratch, the way a real analysis project's
entry point works. This also mirrors the project-folder structure real
HTA agencies (NICE, CADTH) expect submitted models to have: not just a
rendered report, but something an independent reviewer can actually
re-execute end to end.

## Rendering the Quarto workflows

Requires [Quarto](https://quarto.org) (a separate command-line tool,
not an R package):

```
cd workflow_1_trial_analysis && quarto render workflow_1_trial_analysis.qmd
cd workflow_2_decision_model && quarto render workflow_2_decision_model.qmd
cd workflow_3_evidence_synthesis && quarto render workflow_3_evidence_synthesis.qmd
```

Each produces a self-contained `.html` (already included in this repo,
all plots/tables embedded, no external files needed to view it — you
don't need Quarto installed just to *read* the results).

## Validation status (all actually run, not just written)

- Workflow 1: renders clean, 0 errors, all chunks executed.
- Workflow 2: renders clean after one bug fix (`rowSums()` on a single
  matrix row); calibration visibly closes the gap between the naive
  model and Workflow 1's real KM curve.
- Workflow 3: renders clean; NMA network confirmed fully connected
  (`netconnection()`), no detected inconsistency.
- Workflow 4: `Rscript run_all.R` runs start to finish with 0 errors;
  cross-check between the trial-level Cox HR (0.589) and the
  NMA-estimated HR (0.618) land close together, as they should since
  Trial_01 in the evidence network *is* the trial data.

Chapter 36 of the main book reproduces the key figures and numbers
from an actual run of this material as static content, for readers
with only the PDF.

## R package dependencies

`dplyr`, `tidyr`, `ggplot2`, `survival`, `gtsummary`, `mice`,
`MatchIt`, `WeightIt`, `netmeta`, `meta`, `waldo`, `gt`, `tibble`,
`knitr` (Quarto only).
