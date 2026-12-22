# Claude Code Project Guidance

@agent-resources/AGENTS.md

Use the shared instructions as the baseline. Read the repository's `PROJECT.md` and the relevant specialized playbook before substantial work:
- nf-core-style Nextflow pipelines (build with TDD, on IBEX or locally): `agent-resources/instructions/nf-core-pipeline-building.md`
- Nextflow (general): `agent-resources/instructions/nextflow.md`
- HPC analysis: `agent-resources/instructions/hpc.md`
- Scientific writing: `agent-resources/instructions/scientific-writing.md`
- Manuscripts, analysis reports, and briefing slides (every task with scientific content): `agent-resources/instructions/manuscripts-and-reports.md`

Every project ends in a published manuscript. When you do or redo an analysis, write it up in the same task: a Quarto report and revealjs deck per analysis and the project manuscript, under `MANUSCRIPTS/`, as `YYYYMMDD_HHMMSS_`-prefixed snapshots created with `MANUSCRIPTS/_scripts/manuscripts.sh`. Never edit a snapshot in place, and never leave a manuscript that disagrees with the current analysis. Make the reports visual (a figure for every main result, from images the analysis produced or plotted from its data) and render them yourself with `manuscripts.sh render` after every edit; the researcher should never have to render before reading. After rendering, paste a download command in the chat so the researcher can copy it: `getrsync` is an alias on the IBEX HPC only, so check that it exists first; if it does, run `getrsync <absolute path to MANUSCRIPTS>` and paste the `rsync` command it prints, otherwise write that `getrsync` line itself.

For complex or risky changes, present a concise plan before editing. Use tools to verify claims and report only checks actually executed. Do not submit expensive Slurm jobs, delete shared data, or overwrite production outputs without explicit approval.

Extended Nextflow pipeline notes that previously lived in this file are in `DOCS/BUILDING-PIPELINES.md`.

This file is a stub. Delete it with `./agent-resources/uninstall.sh` when agent scaffolding is no longer needed.
