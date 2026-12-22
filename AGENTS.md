# Agent instructions

Canonical rules live in [`agent-resources/AGENTS.md`](agent-resources/AGENTS.md). Read that file before substantive work, then the playbook it names. Paths inside it are relative to `agent-resources/`.

Every project here is meant to end in a published manuscript. Any task that produces or changes scientific content (an analysis, a re-analysis, a result-changing fix) must also create or supersede the Quarto report, slide deck, and project manuscript under [`MANUSCRIPTS/`](MANUSCRIPTS/README.md), as timestamped snapshots that are never edited in place. Reports are visual (a figure for every main result) and are rendered by the agent, never left for the researcher to render. Read [`agent-resources/instructions/manuscripts-and-reports.md`](agent-resources/instructions/manuscripts-and-reports.md) before doing so.

Completion reports use the structure in that file: Changed, Validation, Scientific/operational notes, Not verified, Reproduction, Manuscripts.

When this pipeline no longer needs agent scaffolding, remove this stub and the bundle with `./agent-resources/uninstall.sh`.
