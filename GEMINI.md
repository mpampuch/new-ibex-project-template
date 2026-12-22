# Gemini / Antigravity Project Guidance

Read `agent-resources/AGENTS.md` and the repository's `PROJECT.md` before work. Apply the relevant specialized playbook:
- `agent-resources/instructions/nf-core-pipeline-building.md` (building nf-core-style Nextflow pipelines with TDD, on IBEX or locally)
- `agent-resources/instructions/nextflow.md`
- `agent-resources/instructions/hpc.md`
- `agent-resources/instructions/scientific-writing.md`
- `agent-resources/instructions/manuscripts-and-reports.md` (every task with scientific content)

Every project ends in a published manuscript. When you do or redo an analysis, write it up in the same task: a Quarto report and revealjs deck per analysis and the project manuscript, under `MANUSCRIPTS/`, as `YYYYMMDD_HHMMSS_`-prefixed snapshots created with `MANUSCRIPTS/_scripts/manuscripts.sh`. Never edit a snapshot in place, and never leave a manuscript that disagrees with the current analysis. Make the reports visual (a figure for every main result, from images the analysis produced or plotted from its data) and render them yourself with `manuscripts.sh render` after every edit; the researcher should never have to render before reading. After rendering, paste a download command in the chat so the researcher can copy it: `getrsync` is an alias on the IBEX HPC only, so check that it exists first; if it does, run `getrsync <absolute path to MANUSCRIPTS>` and paste the `rsync` command it prints, otherwise write that `getrsync` line itself.

If this harness does not automatically load referenced files, open them explicitly or include their contents in the task context. Do not claim validation was performed unless commands were executed and results observed. Obtain approval before expensive Slurm submissions or destructive data operations.

This file is a stub. Delete it with `./agent-resources/uninstall.sh` when agent scaffolding is no longer needed.
