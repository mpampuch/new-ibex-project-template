# MANUSCRIPTS

The written record of this project: a manuscript draft, one report per
analysis, and a slide deck next to each. Everything here is Quarto. Documents
render to PDF (Typst), decks render to revealjs HTML.

[`INDEX.md`](INDEX.md) lists the current version of everything. It appears
after the first snapshot is created.

## Layout

```
MANUSCRIPTS/
├── INDEX.md                  generated: current snapshot of every unit
├── _scripts/manuscripts.sh   new / render / index
├── _templates/               manuscript.qmd, report.qmd, slides.qmd, references.bib
├── manuscript/               the project manuscript
│   ├── CHANGELOG.md
│   ├── YYYYMMDD_HHMMSS_manuscript/           current snapshot
│   └── archive/                              superseded snapshots
└── reports/
    └── <analysis-slug>/      one per analysis (read-qc, variant-calling, ...)
        ├── CHANGELOG.md
        ├── YYYYMMDD_HHMMSS_<analysis-slug>/  current snapshot
        └── archive/
```

A snapshot directory holds:

| File | What it is |
| --- | --- |
| `<prefix>_<name>.qmd` / `.pdf` | The document: manuscript draft, or report with Methods, Results, Discussion and Provenance |
| `<prefix>_<name>_slides.qmd` / `.html` | Briefing deck: what was done, what came out, what needs a decision |
| `figures/`, `tables/` | Small final figures, the scripts that draw them, and summary tables used by the two files above |
| `references.bib` | Bibliography for this snapshot |
| `.render-stamp` | Checksum of the sources at the last render, written by `render` |

## How versions work

- The prefix is the local date and time the snapshot was created, for example
  `20261220_150612_`.
- Each unit has exactly one current snapshot. The newest timestamp is the
  current version.
- Updates never overwrite. A new analysis, a re-analysis, or a changed number
  creates a new snapshot, and the previous one moves to `archive/` untouched.
- Each unit's `CHANGELOG.md` says what each snapshot changed and why.
- The manuscript's *Source reports* table names the report snapshot each
  section is based on. A report with a newer snapshot than the one listed means
  the manuscript is out of date.

## Commands

Run from the repository root.

```bash
# start a unit, or supersede its current snapshot
MANUSCRIPTS/_scripts/manuscripts.sh new report <analysis-slug>
MANUSCRIPTS/_scripts/manuscripts.sh new manuscript

# render the current snapshot to PDF and revealjs HTML
MANUSCRIPTS/_scripts/manuscripts.sh render report <analysis-slug>
MANUSCRIPTS/_scripts/manuscripts.sh render manuscript

# rebuild INDEX.md
MANUSCRIPTS/_scripts/manuscripts.sh index
```

Rendering needs [Quarto](https://quarto.org) 1.4 or newer on `PATH`. Typst
ships with Quarto, so no LaTeX install is required.

Whoever edits a snapshot renders it in the same sitting. AI agents render and
check the PDF and deck themselves; the researcher should only ever have to open
them. `INDEX.md` shows `not rendered` or `stale render` for a snapshot whose
sources (text, figures, tables, bibliography) changed after its last render.

## Figures

Reports and decks are visual first: every main result is shown as a figure.
Images the analysis already produced are copied into the snapshot's `figures/`.
Results that only exist as tables or metrics are plotted with a small script
kept next to its output (`figures/mapping-rate.py` writes
`figures/mapping-rate.png`). Scripts only read final output files and draw;
they are run before rendering, not from inside the `.qmd`.

## Rules for whoever writes here, human or AI

The full rules are in
[`agent-resources/instructions/manuscripts-and-reports.md`](../agent-resources/instructions/manuscripts-and-reports.md).
If that bundle has been removed, these are the ones that matter:

1. Every analysis gets a report and a deck. Every report feeds the manuscript.
2. Never edit a snapshot after the fact. Make a new one.
3. Never edit, re-render or delete anything in `archive/`.
4. Every number comes from an actual output file, read when the text is
   written. Nothing from memory, nothing expected, nothing from a failed or
   partial run, and no test-fixture output presented as a finding.
5. Fill in the Provenance table: commit, commands, run names or job IDs,
   paths, versions.
6. After a re-analysis, update every report and manuscript section that used
   the old result, and say what changed.
7. Keep data out of this directory. Figures and small summary tables only.
8. Show results as figures: reuse images the analysis produced, and plot the
   tables and metrics that have none.
9. Render after every edit and check the PDF and deck. Nobody should have to
   render a snapshot before reading it.
10. After rendering, agents run `getrsync <absolute path to MANUSCRIPTS>` and
    paste the `rsync` command it prints in the chat, so the files can be
    copied to a laptop. `getrsync` is an alias on the IBEX HPC only; where it
    does not exist, agents write the `getrsync` line itself instead.
