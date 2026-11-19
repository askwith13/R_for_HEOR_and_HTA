# R for HEOR and HTA — Book Project

A completed 35-chapter book, written in Typst, plus a 36th companion
chapter ("Putting It All Together") summarising a separately-runnable
Quarto/R workflow set — with a companion GitHub repository (no
separate website) containing runnable code, interactive Shiny apps, a
661-question quiz bank, example data sets, the Markdown chapter
summaries and progress-tracking files used during drafting, and the
companion end-to-end workflows themselves.

## Folder layout

```
R_for_HEOR_and_HTA/
├── LICENSE                     <- MIT for companion code only; book content
│                                  All Rights Reserved pending publishing decision
├── CITATION.cff                 <- machine-readable citation metadata (GitHub's
│                                  "Cite this repository" button reads this)
├── CONTRIBUTING.md               <- how to report errors / contribute code,
│                                  quiz fixes, Shiny apps, or data sets
├── R_for_HEOR_and_HTA_Table_of_Contents.md   <- source TOC (35 chapters, 8 parts)
├── typst_project/
│   ├── book.typ              <- main assembly file: page setup, callout
│   │                            box functions, #include list, compile this
│   ├── book.pdf               <- compiled output (661-question quiz bank
│   │                            and 64 companion Shiny apps linked throughout)
│   ├── common.typ             <- shared callout/table helper functions
│   ├── front_matter/          <- title_page, foreword, preface,
│   │                            companion_website, conventions,
│   │                            abbreviations (.typ)
│   ├── chapters/               <- ch01_slug.typ .. ch35_slug.typ, all complete
│   ├── images/                <- r_generated/ (R plots) + conceptual/ (diagrams)
│   └── back_matter/            <- Appendices A-F, References, Index (.typ),
│                                  all complete; Appendix G added for the
│                                  Shiny app list (originally earmarked for
│                                  "Solutions to exercises", now repurposed
│                                  since the quiz/ bank below serves that role)
├── Chapter Markdowns/
│   ├── 00_front_matter.md     <- summary of front matter content
│   └── chNN_slug.md            <- one summary per chapter, written AFTER
│                                  the chapter's .typ file, used as context
│                                  for consistency checks on later chapters
├── code/                       <- companion code repository (auto-extracted)
│   ├── README.md                 <- chapter -> folder -> block-count index
│   └── chNN_slug/                 <- one folder per chapter
│       ├── 01.R, 02.R, ...          <- every code block, individually runnable
│       ├── block_index.md            <- maps each file to its chapter section + .typ lines
│       └── renv.lock                 <- honest per-chapter package manifest (see below)
├── data/                       <- synthetic/openly-licensed datasets (Appendix F);
│                                  see data/README.md for current placeholder status
├── appendix-c-template/        <- forkable starter R project structure (Chapter 2 §2.2,
│                                  Appendix C)
├── shiny_apps/                 <- interactive Shiny apps illustrating selected book
│                                  concepts, one subfolder per app (all 64 candidates
│                                  built and verified — see shiny_apps/README.md and
│                                  progress/shiny_app_candidates.md)
├── quiz/                       <- 661-question quiz bank spanning all 35 chapters,
│                                  as CSV/Markdown plus a runnable Shiny quiz app
│                                  in quiz/app/ — see quiz/README.md
├── companion_end_to_end_workflows/  <- 3 reusable synthetic datasets (CORE-1/2/3)
│                                  threaded through 4 runnable workflows (3 Quarto
│                                  notebooks + 1 script-based pipeline); Chapter 36
│                                  summarises this material in the book itself —
│                                  see companion_end_to_end_workflows/README.md
└── progress/
    ├── book_progress.json      <- single source of truth for what's done
    ├── chapter_quality_rubric.md <- 6-dimension scoring rubric
    ├── image_tracker.md          <- Track 1 (conceptual diagrams) / Track 2 (R plots)
    ├── shiny_app_candidates.md   <- Shiny app planning inventory
    └── jev_scores.csv           <- raw Jev scores per chapter, append-only
```

## Compiling the book

```
cd typst_project
typst compile book.typ book.pdf
```

Typst binary installed at `~/.local/bin/typst` (v0.15.1, musl static
build from github.com/typst/typst releases — not available via apt).

## The companion code repository (`code/`)

Every R (and occasional bash/Dockerfile) code block in the typeset
chapters is extracted into its own standalone, numbered file under
`code/chNN_slug/`, regenerated by:

```
python3 ~/.hermes/scripts/extract_chapter_code.py          # all chapters
python3 ~/.hermes/scripts/extract_chapter_code.py --chapter 10   # one chapter
```

**Never hand-edit files inside `code/chNN_slug/` directly** — edit the
chapter's `.typ` source and re-run the extractor; it deletes and
rewrites each chapter's folder fully from current source every time,
so a direct edit there will be silently overwritten on the next run.

Each chapter folder also gets an honest package manifest,
`renv.lock`, via:

```
python3 ~/.hermes/scripts/generate_chapter_renvlock.py
```

This is NOT a true `renv::snapshot()` lockfile — it lists every
package the chapter's code references, with a REAL version number
where that package is actually installed on the machine that drafted
the book, and an explicit `NOT_VERIFIED_IN_THIS_ENVIRONMENT` marker
for packages referenced but not (yet) installed here. See the
`_comment` field inside any chapter's `renv.lock` for the full policy.
A true frozen lockfile requires installing every package and running
a real `renv::snapshot()` inside that chapter's own project directory
before public release.

## Other companion folders

- **`data/`** — per `data/README.md`: no real data is shipped.
  Several extracted code snippets reference illustrative placeholder
  filenames (e.g. `unit_costs_2023q4.csv`) that do not exist as real
  files here — see that README and Appendix F for the full list and
  the two honest paths (inline-generate synthetically, or ship a real
  synthetic CSV with a data-dictionary entry) to resolve each one
  before public release.
- **`appendix-c-template/`** — a ready-to-fork starter R project,
  built directly from Chapter 2 §2.2's project-structure guidance and
  pointed to by Appendix C.
- **`shiny_apps/`** — all 64 planned candidates now built, run, and
  verified (see `shiny_apps/README.md` for the full list and
  `progress/shiny_app_candidates.md` for the planning inventory and
  selection criteria used to build them).
- **`quiz/`** — a 661-question quiz bank (CSV + Markdown + a runnable
  Shiny app in `quiz/app/`) spanning all 35 chapters. This formally
  serves the role originally earmarked for Appendix G ("Solutions to
  exercises") since no chapter has formal end-of-chapter exercises —
  see `quiz/README.md`. Appendix G itself was repurposed for a List
  of Interactive Shiny Apps once the companion repository was
  published.

There used to be a `solutions/` placeholder folder matching the
original plan for Appendix G ("Solutions to exercises"); it has been
removed. The quiz bank above replaces that role; Appendix G itself
now lists the 64 companion Shiny apps.

## Pace

The book was drafted one chapter per cron tick (5-hour interval), via
the `heor-hta-book-writer` cron job, with manual acceleration on
request throughout. All 35 chapters plus the full back matter
(Appendices A-F, References, Index) are now complete; the cron job is
paused.

## Quality gate

Every chapter was self-critiqued by Claude, then scored by Jev
(TypeSafe AI) across 6 dimensions (see `progress/chapter_quality_rubric.md`).
5 dimensions (coverage, technical_correctness, code_validity,
agency_grounding, internal_consistency) are scored against a compact
structured summary of the chapter; the 6th (readability) is scored
separately against the chapter's actual prose text (see
`jev_score_readability_prose.py` and the rubric doc for why this
split exists). Any dimension below 6/10 triggered one revision pass
before the chapter was marked complete in `book_progress.json`; two
consecutive low scores on the same dimension stopped the loop and
flagged the issue rather than revising indefinitely (see
`progress/book_progress.json`'s run log for the handful of chapters
this applied to).

## License

See `LICENSE`. Companion code (`code/`, `appendix-c-template/`,
`shiny_apps/` once built) is MIT-licensed. The book's own prose and
typeset content (`typst_project/`, `Chapter Markdowns/`) remain All
Rights Reserved pending a publishing decision by the author. The quiz
bank (`quiz/`) follows the companion-code MIT license.
