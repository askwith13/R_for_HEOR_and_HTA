#import "../common.typ": *

= Chapter 36. Putting It All Together

#learning-objectives((
  [Understand how three reusable synthetic datasets -- a patient-level trial, a decision-model parameter set, and a study-level evidence network -- can be threaded through multiple HEOR methods instead of each chapter inventing its own one-off data.],
  [See a full, literally executed pipeline: trial data informing a decision model's calibration target, an evidence network cross-checked against that same trial's own effect estimate, and a final cost-effectiveness/budget-impact package assembled from all three.],
  [Know where to find, and how to run, the actual runnable companion material this chapter summarises -- Quarto notebooks and a script-based pipeline, not just narrative prose.],
))

== 36.1 How this chapter differs from Chapter 35

Chapter 35's six case studies are each genuinely complete *within their own method* -- a decision problem taken from data to a reportable ICER or budget-impact figure, start to finish, for one technique at a time. But each one uses its own fresh, one-off simulated dataset, and several explicitly treat an upstream analytical step as a given input rather than executing it (Case Study B's NMA hazard ratio "has already been run elsewhere"; Case Study F's TB synthesis proceeds "by conceptual reference rather than by re-running any ... code"). That is a deliberate, reasonable choice for a chapter whose job is breadth across six different disease areas and techniques.

This chapter does the opposite: *narrow but literally continuous*. One fictitious trial ("Condition X": New Treatment vs. Standard of Care) feeds three reusable datasets -- a patient-level trial dataset, a decision-model parameter set, and a 10-trial evidence network -- and every downstream step genuinely consumes the previous step's real output. The evidence network's one IPD-available trial *is* this chapter's own trial data, not a stand-in. The decision model's calibration target *is* this trial's own Kaplan-Meier curve, computed from the same patient-level rows, not an assumed number. Nothing here is narrated as "already done elsewhere" -- it is actually run, and the full, runnable source is published alongside this book rather than only described in prose.

#companion-workflow-box("", [four self-contained project folders -- three Quarto notebooks (one per dataset) plus a 9-script pipeline run from a single `Rscript run_all.R` -- with every number below taken directly from an actual execution, not estimated.])

== 36.2 The three datasets

#ref-table(
  [The three reusable companion datasets this chapter's workflows are built on],
  academic-table(
    columns: (1.1fr, 2.2fr, 2.3fr),
    align: (left, left, left),
    header: ([Dataset], [What it is], [Feeds]),
    body: (
      [CORE-1 \ `oncotrial_ipd`], [A fictitious Phase III RCT, 400 randomised patients plus a 300-patient non-randomised extension with deliberate confounding: baseline covariates, longitudinal costs/utilities/PROs with realistic missingness, and both PFS and OS time-to-event endpoints.], [Trial-level analysis; the decision model's calibration target; the evidence network's one IPD trial],
      [CORE-2 \ `oncomodel_inputs`], [A 3-state (Stable/Progressed/Dead) decision-model parameter set: transition probabilities, costs, utilities, PSA distributions, and a 5-year budget-impact uptake schedule -- deliberately NOT pre-fitted to CORE-1's real data.], [The calibrated Markov model, PSA, VOI, and budget impact],
      [CORE-3 \ `oncolit_network`], [A connected network of 10 fictitious trials across 4 treatments, including two independently-perturbed literature-extraction copies for a dual-extraction QA exercise.], [Pairwise meta-analysis, network meta-analysis, and the IPD/aggregate-data structure population-adjustment methods need],
    ),
    footer: none,
  ),
)

All three are synthetic and fully reproducible (fixed `set.seed()` values throughout) -- no real patient, trial, or registry data appears anywhere in this chapter or its companion material, consistent with this book's data policy (Appendix F).

== 36.3 Workflow 1: trial-level analysis

Chapter 7's missing-data methods, Chapter 8's utility analysis, Chapter 9's costing, Chapter 10's survival analysis, Chapter 15's causal inference, and Chapter 16's regression all operate on the *same* 400-patient trial in this chapter, rather than six different simulated cohorts.

Follow-up data carries genuine, severity-dependent missingness -- 6.1% of `utility_score` among Mild patients, rising to 9.5% (Moderate) and 12.2% (Severe) -- a real MAR mechanism multiple imputation can detect and handle, not an injected artefact described only in prose. A Cox model adjusting for severity and age gives a hazard ratio of 0.589 (New Treatment vs. Standard of Care); unadjusted Kaplan-Meier medians are 12.1 months vs. 7.9 months.

#figure(
  image("../images/r_generated/ch36_km_curves.png", width: 95%),
  caption: [Progression-free and overall survival, Kaplan-Meier, by arm -- this chapter's trial dataset, both endpoints.],
) <fig-ch36-km>

On the non-randomised 300-patient extension, where younger/milder/less-comorbid patients were preferentially assigned New Treatment, a naive comparison gives HR 0.49 for New Treatment vs. Standard of Care (95% CI 0.37 to 0.65; the notebook prints the reciprocal, 2.04, because R's `coxph()` reports Standard of Care relative to the reference level New Treatment). One-to-one nearest-neighbour propensity-score matching on age, severity and comorbidity gives HR 0.37 (95% CI 0.27 to 0.51; printed as 2.70), which is not closer to the randomised trial's 0.589 -- it is further away. Matching only balances the measured covariates (and with fewer controls than treated patients, not every treated patient finds a match), so it cannot be expected to recover the randomised effect by itself; the point of this section is Chapter 15's cautionary lesson that a propensity-score estimate from non-randomised data should be compared against, and not assumed to equal, trial evidence. Always check the orientation of a printed hazard ratio before comparing estimates.

== 36.4 Workflow 2: the decision model, calibrated against real trial data

CORE-2's transition probabilities are an honest first guess, not fitted to this chapter's own trial data -- the naive model overstates 6-month survival (91.2% vs. the trial's actual 75.1% for New Treatment). Chapter 27's calibration exercise has a genuine target to fit against: a single death-transition multiplier per arm (3.05x for New Treatment, 3.47x for Standard of Care) brings the model's month-12 survival to within rounding of the real KM curve.

#figure(
  image("../images/r_generated/ch36_calibration.png", width: 100%),
  caption: [The naive (uncalibrated) model's survival vs. the calibrated model vs. the trial's own observed Kaplan-Meier curve, by arm.],
) <fig-ch36-calibration>

On the calibrated model: a base-case ICER of 61,847 per QALY; a 1,000-draw PSA giving a mean ICER of 95,309 per QALY (ICER distributions routinely diverge from the point estimate this much -- a known property of ratio estimators under PSA, not an error); and a per-patient expected value of perfect information of \$203.45 at a \$50,000/QALY willingness-to-pay threshold.

#figure(
  image("../images/r_generated/ch36_ce_plane_ceac.png", width: 100%),
  caption: [Cost-effectiveness plane and cost-effectiveness acceptability curve, 1,000 PSA draws on the calibrated model.],
) <fig-ch36-ceac>

== 36.5 Workflow 3: evidence synthesis across a 10-trial network

Before any synthesis, two independent reviewers' literature extractions are compared with `waldo::compare()`, which catches a sample-size typo, a missed standard error, a mislabelled publication year, and a reworded-but-logically-identical comparison direction -- four distinct, realistic discrepancies a dual-extraction QA step exists to catch (Chapter 6).

The resulting 10-trial, 4-treatment network is confirmed fully connected (`netconnection()`: 1 network, 10 studies, 4 treatments), with no detected inconsistency between direct and indirect evidence.

#figure(
  image("../images/r_generated/ch36_nma_network.png", width: 75%),
  caption: [The evidence network: 4 treatments, 10 trials, numbers on each edge are the trial count for that direct comparison.],
) <fig-ch36-network>

The network meta-analysis estimates New Treatment's hazard ratio vs. Standard of Care at 0.618 -- close to, but not identical to, this chapter's own trial-level estimate of 0.589, exactly as expected: the trial *is* one of the ten pieces of evidence feeding the network, with the other nine contributing additional, independent information. Only this chapter's own trial has patient-level data available; every other trial in the network is aggregate-only, which is precisely the structure Chapter 13's population-adjusted indirect comparison methods are built to use.

== 36.6 Workflow 4: the full case study, as a single runnable pipeline

Unlike the three notebooks above, this workflow is nine numbered plain R scripts (`01_import_trial_data.R` through `09_generate_summary_report.R`), run in sequence from one entry point:

```r
Rscript run_all.R
```

Each script in the sequence genuinely depends on the previous ones' actual output in the same R session -- the calibration step reads the real trial data imported two scripts earlier; the final summary report pulls its numbers from variables computed by every prior script, not from hand-typed values. This mirrors the project-folder structure real HTA agencies' submission requirements actually expect (Chapter 31): a self-contained, independently re-runnable pipeline, not a document describing results.

#report-table(
  [Final consistency check across this chapter's three datasets, as written by Workflow 4's own summary script],
  academic-table(
    columns: (2.6fr, 1.4fr),
    align: (left, right),
    header: ([Estimate of New Treatment's effect vs. Standard of Care], [Estimate (hazard ratio, or ICER in currency per QALY)]),
    body: (
      [Trial-level Cox model (Workflow 1 / CORE-1 alone)], [0.589],
      [Network meta-analysis (Workflow 3 / CORE-3, 10 trials)], [0.618],
      [Base-case ICER (calibrated decision model)], [61,847 / QALY],
      [PSA mean ICER (n=1,000 draws)], [95,309 / QALY],
    ),
    footer: (table.cell(colspan: 2)[All figures taken directly from an actual execution of `run_all.R`, not independently re-derived for this table.],),
  ),
)

== 36.7 Requirements and where to find everything

#companion-workflow-box("", [the top-level README lists all R package dependencies (all confirmed already installed where this book's companion code was developed) and exact render/run commands for all four workflows.])

Rendering the three Quarto notebooks requires Quarto itself (not an R package -- a separate command-line tool, see `https://quarto.org`); Workflow 4 requires only R and the same packages as the rest of this book's companion code. Every number in this chapter was taken from an actual run of this material, immediately before this chapter was written -- not estimated, and not carried over from an earlier, possibly-stale run.
