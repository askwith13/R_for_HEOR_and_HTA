# Quiz images that no longer match the corrected chapters

Text of the questions was patched; these PNGs still show old content and need redrawing. **All 12 were redrawn on 2026-12-10** (old versions are not kept in the repo).

- **Q052** (`images/Q052.png`): Image labels the bottom-right (ΔC<0, ΔE>0) point as 'NW point' and the stem put dominance in the wrong quadrant; chapter figure now: NW = dominated, SE = dominant. Relabel the ΔC<0, ΔE>0 point as 'SE point'.
- **Q081** (`images/Q081.png`): Shows 'Records excluded at title/abstract (n = 2,238)'; chapter now says 3,156 (3,198 − 42).
- **Q086** (`images/Q086.png`): Okafor2022 Overall shown green (Low); chapter now has Overall = 'Some concerns' (D2 = Some concerns).
- **Q471** (`images/Q471.png`): Same grid as Q086: Okafor2022 Overall shown green (Low); chapter now 'Some concerns'.
- **Q191** (`images/Q191.png`): Title/subtitle say 'bulk weighted near zero' (bulk peaks ~0.3-0.7); chapter now says the remaining 385 patients are down-weighted to about 0.8 (15 weights of 10 + 385 of 0.8 give ESS 120). Minor: relabel subtitle.
- **Q312** (`images/Q312.png`): Shows old bars (self-presentation ~268 vs ~190, screening ~78, within-2-years ~94 vs ~172); chapter figure regenerated from real run: self-presented 428 vs 256, screen-detected 0 vs 257, detected within 2 years 169 vs 258. Copy typst_project/images/r_generated/ch21_screening_detection_bars.png.
- **Q358** (`images/Q358.png`): Bars show Drug A highest (~0.72 sum / ~0.70 product), B ~0.68/0.65, C ~0.55/0.31 on a 0-1 scale; chapter table (tab-ch24-mcda-scores) has sum A 67.5, B 69.5, C 68.0 and product A 66.49, B 68.48, C 64.53 (Drug B highest in both). Redraw from the table.
- **Q371** (`images/Q371.png`): tornado axis/base-case line centred on old NMB ~8,000 with cure bar 3,600-11,500; chapter now has base 4,444 and cure range 2,071-6,327 (ranking unchanged)
- **Q554** (`images/Q554.png`): running-mean cost plotted at ~903-1001 and ending ~994; chapter now reports 954.93/955.90/956.22/956.59/956.17 at N=100/500/1000/1500/2000
- **Q382** (`images/Q382.png`): CE plane shows old single-arm-style cloud (inc cost ~-650, QALY -0.3 to 0.25); chapter psa_df now has mean inc cost -92.53, mean inc QALY 0.0729, 89.85% positive NMB
- **Q425** (`images/Q425.png`): bars/subtitle show model 78%, gap 4 pp, ~5.41%; chapter now 79.8%, 5.8 pp, ~7.84%
- **Q611** (`images/Q611.png`): Image shows an old 4-column table (no Comparator/Uncertainty columns; CADTH 'Per current guidance', IQWiG 3%, HAS 'Varies by guidance', HTAIn 'Per Indian guidance', CADTH ~$50k CAD/QALY, HTAIn ~1x GDP per capita, ICER $100-150k/QALY, perspectives differ). Chapter now has 6 columns with CADTH 1.5%, IQWiG 'Set federally', HAS 2.5% (to 1.5% after 30 yrs), HTAIn 3% (abridged societal; payer results shown), ICER 'Healthcare sector; modified societal'. Redraw from the current ref-table; patched text/options assume the new image.
