# Minimal Dataset Plan — *R for HEOR and HTA*

**Goal:** instead of each chapter generating its own one-off random data (the book's current practice — 35 chapters, 35 unrelated synthetic scenarios), give the reader **one continuous narrative thread**: the same fictitious disease area and trial, reused and extended chapter to chapter, so the book reads as one end-to-end analysis rather than 35 disconnected snippets.

Everything below is clearly-fictitious, illustrative data — consistent with the book's existing policy (Appendix F) of never using real patient-level or licensed data.

---

## The 3 core datasets

### CORE-1 — `oncotrial_ipd` (patient-level trial data)
A fictitious Phase III RCT: **New Treatment vs. Standard of Care**, two tables:
- **Baseline** (1 row/patient): `patient_id`, `arm`, `age`, `sex`, `baseline_severity`, `comorbidity_index`, `site`
- **Follow-up** (1 row/patient/visit, long format): `visit_date`, `cost_drug`, `cost_hospitalisation`, `cost_outpatient`, `utility_score`, `pro_score`, `ae_flag`, plus `time_to_event`/`event_indicator`/`censor_date` for survival
- Deliberate, controlled **missingness** built into `utility_score`/`cost_*` (MAR mechanism tied to severity) for the missing-data chapter
- A non-randomised **observational extension** (same variables, confounded treatment assignment) for the causal-inference chapter

**Reused by:** Ch5 (file-format variations), Ch6 (QA-extraction variant), Ch7 (missing data), Ch8 (utilities), Ch9 (costs), Ch10 (survival), Ch15 (RWE/causal inference), Ch16 (regression), Ch30 (pipeline raw input), Ch33 (PRO), Ch35 (centerpiece case study) — **11 chapters**.

### CORE-2 — `oncomodel_inputs` (decision-model parameter set)
Small reference tables, not patient-level: health states (e.g. Stable / Progressed / Dead), base-case transition probabilities + PSA distribution parameters (mean, SE, distribution family per parameter), cost-per-state, utility-per-state, discount rates, and population/uptake inputs for budget impact (eligible population, market share schedule).

**Reused by:** Ch17–Ch27 (decision modelling, decision trees, Markov cohort, partitioned survival — driven by CORE-1's survival curve, microsimulation, DES, budget impact, CBA/DCEA/ECEA, uncertainty/PSA, VOI, calibration — calibrated against CORE-1's observed Kaplan-Meier curve), plus Ch35 — **12 chapters**.

### CORE-3 — `oncolit_network` (study-level evidence network)
~8–12 fictitious trials (CORE-1 is one of them) reporting arm-level event counts/hazard ratios/sample sizes across a small network of 3–4 treatments.

**Reused by:** Ch11 (meta-analysis), Ch12 (ITC/NMA), Ch13 (population-adjusted indirect comparison — CORE-1 supplies the one IPD trial, the rest are aggregate-only, which is exactly what this chapter's methods need), Ch14 (Bayesian methods, e.g. Bayesian meta-analysis on CORE-3) — **4 chapters**.

---

## Variations, not new datasets (derived packaging only)

- **Ch5** (file-import mechanics): the same CORE-1 baseline subset, exported four ways — `.csv`, `.xlsx` (multi-sheet), `.sas7bdat`, `.dta` — so the *numbers* stay identical, only the *format* changes, which is the actual lesson.
- **Ch6** (dual-extraction QA): two independently perturbed copies of a CORE-3 literature summary ("reviewer A" / "reviewer B"), for the `waldo`-diff lesson.
- **Ch30** (pipeline): a deliberately messy/raw, uncleaned version of CORE-1's baseline extract as `raw_cohort.csv` — inconsistent date formats, stray whitespace — as the pipeline's first `tar_target()` input.

## Chapters needing no dedicated data
Ch1–4 (foundations, conceptual), Ch28 (reproducible reporting — illustrates process, not a new dataset), Ch29 (Shiny — wraps whichever of the 3 core datasets the specific app uses), Ch31/32/34 (agency requirements, special topics, emerging methods — narrative/methodological, draw on CORE-1–3 for any worked illustration).

---

## Coverage math
**3 core datasets + 3 lightweight derived variations** cover essentially the whole book (27 of 35 chapters directly; the rest are conceptual chapters that don't need dedicated data). That's the minimum that still lets a reader follow one disease area end-to-end — baseline data → costs/utilities/survival → missing-data handling → regression and causal inference → meta-analysis and NMA → every decision-modelling technique → uncertainty, VOI, calibration → a final worked case study assembling all three.

---

## Reliability of generation — direct answer

Yes, I can generate internally-consistent, reproducible synthetic data for all three: fixed `set.seed()`, realistic distributional choices (e.g. Weibull/exponential survival conditioned on treatment + covariates, gamma-distributed costs, correlated utility decrements with severity, a controlled MAR missingness mechanism), and I will validate the output myself before handing it over — checking summary statistics, KM curves, and cross-table consistency (e.g. CORE-1's observed survival roughly matching what CORE-2's Markov model should calibrate to) land in a clinically *plausible* range.

What I can't claim: real-world validity. These numbers won't be sourced from actual trial or registry data — they're illustrative, exactly like the book's existing policy already states. "Good" here means statistically coherent and pedagogically sound, not epidemiologically true.

**Next step, if you want to proceed:** I'd build CORE-1 first (it's the backbone 11 other chapters lean on), hand you the R generation script + the resulting files for a look, then CORE-2 and CORE-3. Want me to start with CORE-1?
