# Manuscripts, Analysis Reports, and Briefing Slides

Paths starting with `MANUSCRIPTS/` are relative to the repository root. Other
paths are relative to this file.

This playbook applies to **every** task that produces or changes scientific
content: a new analysis, a re-analysis, a pipeline run whose results will be
used, a changed parameter or threshold, a corrected bug that moves a number, a
new figure. It applies to every AI agent working in the repository, not only
the one that started the project. It adds to `../AGENTS.md` and
`scientific-writing.md` and does not weaken either.

## 1. Why this exists

The researcher is a scientist, and the end product of every project is a
published manuscript. Code and results that are not written up are unfinished
work. So the write-up is drafted alongside the analysis, by the agent that did
the analysis, while the details are still known:

- A **report** per analysis, with Methods, Results and Discussion.
- A **project manuscript** assembled from those reports.
- A **slide deck** next to each of them, so the researcher can see quickly
  what the agent did and check it.

All of it is Quarto. Documents render to PDF, decks render to revealjs HTML.

The second purpose is accuracy over time. Analyses get rerun. A manuscript
that still carries the numbers from the previous run is worse than no
manuscript, because it looks finished. The documents must always describe the
current state of the project.

## 2. Who reads it

The researcher is at senior PhD level with a background in genetics,
biochemistry, bioinformatics and genomics. Write for that reader:

- Do not explain what RNA-seq, a k-mer, a p-value or an alignment is.
- Do explain everything specific to this work: what was run, on which samples,
  with which parameters, and above all every choice the agent made that the
  researcher did not specify.
- The manuscript itself is written for the target journal's readers
  (`../../PROJECT.md`). The decks are written for the researcher.

## 3. Layout

```
MANUSCRIPTS/
├── README.md                 how the directory works
├── INDEX.md                  generated: current snapshot of every unit
├── _scripts/manuscripts.sh   new / render / index
├── _templates/               manuscript.qmd, report.qmd, slides.qmd, references.bib
├── manuscript/               the project manuscript (one per project)
│   ├── CHANGELOG.md
│   ├── 20261220_150612_manuscript/           current snapshot (exactly one)
│   │   ├── 20261220_150612_manuscript.qmd
│   │   ├── 20261220_150612_manuscript.pdf
│   │   ├── 20261220_150612_manuscript_slides.qmd
│   │   ├── 20261220_150612_manuscript_slides.html
│   │   ├── figures/  tables/  references.bib
│   └── archive/                              superseded snapshots, unchanged
└── reports/
    └── <analysis-slug>/      one per analysis, kebab-case (read-qc, variant-calling)
        ├── CHANGELOG.md
        ├── 20261220_150612_<analysis-slug>/  current snapshot (exactly one)
        │   ├── 20261220_150612_<analysis-slug>.qmd
        │   ├── 20261220_150612_<analysis-slug>.pdf
        │   ├── 20261220_150612_<analysis-slug>_slides.qmd
        │   ├── 20261220_150612_<analysis-slug>_slides.html
        │   ├── figures/  tables/  references.bib
        └── archive/
```

A **unit** is the project manuscript or one analysis report. A **snapshot** is
one timestamped directory holding the document, its deck, and everything they
need to render. The prefix is `YYYYMMDD_HHMMSS_` in local time (`date
+%Y%m%d_%H%M%S`), taken when the snapshot is created. Never type a timestamp by
hand and never reuse one.

Rules that keep this readable:

- Each unit has exactly one current snapshot. Everything older is in
  `archive/`. The newest timestamp is always the current version.
- Archived snapshots are a record. Do not edit, re-render, rename or delete
  them.
- A snapshot is self-contained. Its figures, tables and bibliography live
  inside it, so an archived snapshot still renders and still shows what was
  believed at the time.
- Nothing else goes in `MANUSCRIPTS/`. Raw data, intermediate files and large
  results stay where the pipeline or analysis writes them.

## 4. The rule: no snapshot is edited after the fact

A substantive update is a new snapshot. Do not open the current `.qmd` and
change a number in place.

```bash
# first write-up of an analysis, or a new snapshot superseding the current one
MANUSCRIPTS/_scripts/manuscripts.sh new report <analysis-slug>
MANUSCRIPTS/_scripts/manuscripts.sh new manuscript

# after editing
MANUSCRIPTS/_scripts/manuscripts.sh render report <analysis-slug>
MANUSCRIPTS/_scripts/manuscripts.sh render manuscript
```

`new` copies the current snapshot to a new timestamped directory, renames the
files, updates `date` and `snapshot-id` in the front matter, removes the old
rendered PDF and HTML from the copy, moves the old snapshot to `archive/`, adds
an entry to the unit's `CHANGELOG.md`, and rewrites `INDEX.md`. With no current
snapshot it starts from `_templates/`. Use the script rather than doing these
steps by hand; if it cannot run, do the same steps manually and say so.

What needs a new snapshot:

- Any change to data, samples, parameters, thresholds, software versions,
  references, statistics, numbers, figures, tables or conclusions.
- A re-analysis, even when the numbers come out the same (record that they did).
- A rewrite of a section's argument or interpretation.

What does not: finishing the snapshot you created in this same task, and
fixing a typo or a broken render in it before it has been handed to the
researcher. If in doubt, make a new snapshot. They are cheap.

## 5. What to do, by situation

### 5.1 New analysis or piece of work

1. Pick a slug that names the analysis, not the date or the tool
   (`differential-expression`, not `deseq2-run-3`). Check `INDEX.md` first: if
   a report for this analysis already exists, this is a re-analysis (5.2).
2. `manuscripts.sh new report <slug>`.
3. Write the report (section 6) and its deck (section 7) from the actual
   outputs.
4. Fill in the `CHANGELOG.md` entry.
5. Render. Confirm the PDF and HTML exist.
6. Update the project manuscript (5.3).

### 5.2 Re-analysis, correction, or changed inputs

The researcher asking for something to be re-analysed means the documents are
now wrong until proven otherwise.

1. Find every unit that depends on what changed. Search, do not rely on memory:
   `rg -l "<slug>|<figure name>|<old value>" MANUSCRIPTS --glob '!**/archive/**'`.
   Check the project manuscript's *Source reports* table and the *Provenance*
   table of each report.
2. `manuscripts.sh new report <slug>` for each affected report.
3. Replace every affected number, figure and table from the new outputs.
   Regenerate figures; do not keep an old figure next to new numbers. Update
   Methods if a tool, version or parameter changed. Re-read the Discussion: a
   changed result can invalidate an interpretation written for the old one.
4. In the `CHANGELOG.md` entry, state what moved (old value → new value) and
   whether any conclusion changed. In the deck, fill *What changed since the
   last snapshot* with the same.
5. Render, then update the project manuscript (5.3).
6. Tell the researcher plainly which numbers and conclusions changed. A result
   that got weaker or disappeared is reported with the same prominence as one
   that got stronger.

### 5.3 Keeping the project manuscript in step

Whenever a report gets a new snapshot:

1. `manuscripts.sh new manuscript`.
2. Carry the report's Methods, Results and Discussion content into the matching
   manuscript sections, edited to manuscript length and voice.
3. Update the *Source reports* table so each row names the report snapshot the
   text is based on.
4. Check the whole manuscript for statements that depended on the old result:
   Abstract, Introduction framing, Discussion, figure legends, and counts given
   in words.
5. Update the manuscript deck, fill the changelog entry, render.

If the manuscript cannot be brought up to date in this task, do not leave it
looking current. Create the new snapshot anyway and put a visible note at the
top of the document naming the sections that are stale and the report snapshot
they should be updated from. Report it under *Not verified*.

### 5.4 Work with no scientific result yet

Pure infrastructure work (a module scaffold, a test fixture, a refactor with
identical outputs) still belongs in Methods eventually. Add or update the
Methods text of the relevant report when the behaviour it describes exists. If
nothing reportable changed, say so in the completion report instead of creating
an empty snapshot.

### 5.5 Before finishing any task

- Does `INDEX.md` list a rendered PDF and deck for every unit you touched?
- Does every report snapshot newer than the manuscript's *Source reports*
  entry have a reason to be newer? If not, the manuscript is stale.
- Is every `TODO` in the snapshots you created gone or replaced by an explicit
  "not done yet"?

## 6. Content rules

`../AGENTS.md` (scientific integrity) and `scientific-writing.md` apply in
full. In addition:

- **Every number comes from a file.** Read values from the actual output
  (table, log, MultiQC data, test result) at the time of writing. Never write a
  number from memory, from an earlier snapshot, or from what the result is
  expected to be. If the output is not available, write "not yet available" and
  list it as an open item.
- **Provenance is mandatory.** Each report's *Provenance* table records the
  repository commit, the exact commands, run names or Slurm job IDs, input and
  output paths, software and container versions, reference build and
  annotation, and seeds. Write "not recorded" rather than guessing.
- **Methods are reproducible prose**, past tense, ready to move into the
  manuscript: tool, version, non-default parameters, reference versions, sample
  inclusion and exclusion with reasons, statistical tests and corrections.
- **Results state what was observed.** Interpretation goes in the Discussion.
  Hypotheses are labelled as hypotheses. Negative and null results stay in.
- **Test data is not a result.** Output from stubs, subsampled fixtures or test
  profiles may be described as validation of the method. It is never reported
  as a biological finding.
- **Partial or failed runs are not results.** Do not report numbers from an
  incomplete job.
- **Citations are checked.** Add a `references.bib` entry only after verifying
  it against the publisher, PubMed or Crossref. Mark an unchecked entry
  `note = {UNVERIFIED}` and list it in the completion report.
- **Say who wrote it.** The front matter and changelog name the agent and
  model that drafted the snapshot, and whether the researcher has reviewed it.
  An AI is never listed as an author of the manuscript.
- **Follow the author's voice.** Read `../writing/STYLE.md`. Until it is
  calibrated, write plainly and state that the style is provisional.
- **Figures and tables.** Copy the final figure files into the snapshot's
  `figures/` and small summary tables into `tables/`. Keep them small (plots
  and summary tables, not data). Record the script and input that produced
  each one in Provenance. Do not put controlled-access or identifiable data in
  a snapshot.

## 7. The decks

One deck per snapshot, from `_templates/slides.qmd`. It is a briefing, not a
conference talk.

- 8 to 15 slides, one idea each. Lead with the result, not the history.
- First slide: question, what was done, main result with its number, what
  needs the researcher's decision.
- Always include: what changed since the last snapshot; inputs; workflow with
  tools and versions; **choices the agent made that the researcher did not
  specify**; checks run and their real outcome; caveats; decisions needed;
  where everything is.
- Numbers on slides are the same numbers as in the document of the same
  snapshot.
- Prefer a figure or a small table to a paragraph.

## 8. Quarto

- Documents use `format: typst` (PDF without a LaTeX install). Decks use
  `format: revealjs` with `embed-resources: true`, so each deck is one HTML
  file that opens offline. Keep these settings unless the researcher asks for a
  change; switch to a journal's LaTeX template only on request.
- Check `quarto --version` before rendering. Do not guess a module or
  environment name on the cluster. If Quarto is unavailable, leave the `.qmd`
  files correct and complete, report that nothing was rendered, and give the
  render command.
- Do not run analyses inside a `.qmd`. Heavy computation belongs to the
  pipeline or analysis scripts. A document may read a small table from its own
  `tables/` directory to print it; anything more belongs upstream. Rendering
  must be fast and must not submit jobs.
- Open the rendered PDF or HTML and check it before reporting it as done: a
  render that exits 0 can still have a missing figure or an unresolved
  cross-reference.
- Rendered PDFs and HTML decks are committed together with their sources.

## 9. Git

Commit a snapshot as one unit: sources, rendered outputs, the archive move, the
`CHANGELOG.md` entry and `INDEX.md`. Commit and push only when the researcher
asks. Do not rewrite history to remove an archived snapshot.

## 10. Completion report

Add to the report structure in `../AGENTS.md`:

- **Manuscripts:** snapshots created (paths), what they supersede, which
  numbers or conclusions changed, whether PDF and deck were rendered and
  checked, and anything left stale or unverified.
