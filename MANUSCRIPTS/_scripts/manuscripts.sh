#!/usr/bin/env bash
# Manage timestamped snapshots of the project manuscript and analysis reports.
#
#   manuscripts.sh new manuscript            start or supersede the project manuscript
#   manuscripts.sh new report <slug>         start or supersede one analysis report
#   manuscripts.sh render manuscript         render the current snapshot (PDF + slides)
#   manuscripts.sh render report <slug>
#   manuscripts.sh index                     rewrite MANUSCRIPTS/INDEX.md
#
# Render after every edit. "render" records a checksum of the snapshot's sources
# in .render-stamp; "index" marks a unit "stale render" when they have changed.
#
# "new" never edits a snapshot in place. It copies the current snapshot to a
# new YYYYMMDD_HHMMSS_<name>/ directory, moves the old one to archive/, and
# drops the old rendered PDF/HTML from the copy so they cannot pass as current.
# Layout and rules: MANUSCRIPTS/README.md.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
templates="$root/_templates"
ts_glob='[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]_[0-9][0-9][0-9][0-9][0-9][0-9]'

die() { echo "ERROR: $*" >&2; exit 2; }

usage() {
  sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

# Sets: kind, name, unit_dir
resolve_unit() {
  kind="${1:-}"
  case "$kind" in
    manuscript)
      name="manuscript"
      unit_dir="$root/manuscript"
      ;;
    report)
      name="${2:-}"
      [[ -n "$name" ]] || die "report needs a slug, e.g. 'report read-qc'"
      [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "slug must be kebab-case (a-z, 0-9, hyphen): $name"
      [[ "$name" != "manuscript" ]] || die "'manuscript' is reserved for the project manuscript"
      unit_dir="$root/reports/$name"
      ;;
    *) usage ;;
  esac
}

# Prints the current snapshot directory of a unit, or nothing if there is none.
current_snapshot() {
  local dir="$1" found=() d
  [[ -d "$dir" ]] || return 0
  for d in "$dir"/${ts_glob}_*/; do
    [[ -d "$d" ]] && found+=("${d%/}")
  done
  if (( ${#found[@]} > 1 )); then
    die "more than one current snapshot in $dir; move the superseded ones to archive/ first"
  fi
  if (( ${#found[@]} == 1 )); then printf '%s\n' "${found[0]}"; fi
}

# Prints a checksum of everything a snapshot is rendered from: every file in it
# except the rendered PDF and deck, Quarto's working files, and the stamp.
source_checksum() {
  local snap="$1" base f
  base="$(basename "$snap")"
  (
    cd "$snap"
    find . -type f \
      ! -path './.quarto/*' ! -path './*_files/*' \
      ! -name '.render-stamp' ! -name '.DS_Store' ! -name '.gitkeep' \
      ! -path "./$base.pdf" ! -path "./${base}_slides.html" \
      | LC_ALL=C sort \
      | while IFS= read -r f; do cksum "$f"; done \
      | cksum
  )
}

# Succeeds when the snapshot's sources match the checksum recorded at render.
render_is_fresh() {
  local snap="$1"
  [[ -f "$snap/.render-stamp" ]] || return 1
  [[ "$(cat "$snap/.render-stamp")" == "$(source_checksum "$snap")" ]]
}

# Rewrite snapshot-id and date in the YAML front matter of a .qmd file.
stamp_front_matter() {
  local file="$1" ts="$2" human tmp
  human="${ts:0:4}-${ts:4:2}-${ts:6:2} ${ts:9:2}:${ts:11:2}:${ts:13:2}"
  tmp="$file.stamp.$$"
  awk -v ts="$ts" -v human="$human" '
    /^---[[:space:]]*$/ { fences++; print; next }
    fences == 1 && /^snapshot-id:/ { print "snapshot-id: \"" ts "\""; next }
    fences == 1 && /^date:/        { print "date: \"" human "\""; next }
    { print }
  ' "$file" > "$tmp"
  mv "$tmp" "$file"
}

cmd_new() {
  resolve_unit "$@"
  local ts old new old_ts f base
  ts="$(date +%Y%m%d_%H%M%S)"
  old="$(current_snapshot "$unit_dir")"
  new="$unit_dir/${ts}_${name}"
  [[ ! -e "$new" ]] || die "$new already exists"
  mkdir -p "$unit_dir"

  if [[ -n "$old" ]]; then
    old_ts="$(basename "$old")"; old_ts="${old_ts:0:15}"
    cp -R "$old" "$new"
    rm -rf "$new/.quarto" "$new"/*_files
    rm -f "$new/.render-stamp"
    rm -f "$new/${old_ts}_${name}.pdf" "$new/${old_ts}_${name}_slides.html"
    for f in "$new/${old_ts}_"*; do
      [[ -e "$f" ]] || continue
      base="$(basename "$f")"
      mv "$f" "$new/${ts}_${base:16}"
    done
    mkdir -p "$unit_dir/archive"
    mv "$old" "$unit_dir/archive/"
  else
    old_ts=""
    mkdir -p "$new/figures" "$new/tables"
    touch "$new/figures/.gitkeep" "$new/tables/.gitkeep"
    if [[ "$kind" == "manuscript" ]]; then
      cp "$templates/manuscript.qmd" "$new/${ts}_${name}.qmd"
    else
      cp "$templates/report.qmd" "$new/${ts}_${name}.qmd"
    fi
    cp "$templates/slides.qmd" "$new/${ts}_${name}_slides.qmd"
    cp "$templates/references.bib" "$new/references.bib"
  fi

  for f in "$new/${ts}_${name}.qmd" "$new/${ts}_${name}_slides.qmd"; do
    [[ -f "$f" ]] && stamp_front_matter "$f" "$ts"
  done

  if [[ ! -f "$unit_dir/CHANGELOG.md" ]]; then
    printf '# Changelog: %s\n\nNewest first. One entry per snapshot.\n' "$name" > "$unit_dir/CHANGELOG.md"
  fi
  {
    printf '\n## %s\n\n' "$ts"
    printf -- '- Supersedes: %s\n' "${old_ts:-none (first snapshot)}"
    printf -- '- Written by: TODO (agent/model and person)\n'
    printf -- '- Reason: TODO (new analysis, re-analysis, correction, text revision)\n'
    printf -- '- What changed: TODO (sections, numbers, figures, conclusions)\n'
    printf -- '- Analysis state: TODO (git commit, run names/job IDs, output paths)\n'
  } > "$unit_dir/CHANGELOG.entry.$$"
  # Keep the title block, then the new entry, then older entries.
  {
    sed -n '1,3p' "$unit_dir/CHANGELOG.md"
    cat "$unit_dir/CHANGELOG.entry.$$"
    sed -n '4,$p' "$unit_dir/CHANGELOG.md"
  } > "$unit_dir/CHANGELOG.new.$$"
  mv "$unit_dir/CHANGELOG.new.$$" "$unit_dir/CHANGELOG.md"
  rm -f "$unit_dir/CHANGELOG.entry.$$"

  cmd_index >/dev/null
  echo "Snapshot: $new"
  if [[ -n "$old" ]]; then
    echo "Archived: $unit_dir/archive/$(basename "$old")"
  fi
  echo "Next: edit the .qmd files, add figures to figures/, fill the CHANGELOG.md entry."
  echo "Then render it yourself before finishing (and again after any later edit):"
  if [[ "$kind" == "manuscript" ]]; then
    echo "  $0 render manuscript"
  else
    echo "  $0 render report $name"
  fi
}

cmd_render() {
  resolve_unit "$@"
  local snap base
  command -v quarto >/dev/null 2>&1 || die "quarto not found on PATH; the snapshot is NOT rendered"
  snap="$(current_snapshot "$unit_dir")"
  [[ -n "$snap" ]] || die "no current snapshot for $name; run '$0 new ...' first"
  base="$(basename "$snap")"
  rm -f "$snap/.render-stamp"
  quarto render "$snap/$base.qmd"
  quarto render "$snap/${base}_slides.qmd"
  [[ -s "$snap/$base.pdf" ]] || die "expected $snap/$base.pdf was not produced"
  [[ -s "$snap/${base}_slides.html" ]] || die "expected $snap/${base}_slides.html was not produced"
  source_checksum "$snap" > "$snap/.render-stamp"
  cmd_index >/dev/null
  echo "Rendered: $snap/$base.pdf"
  echo "Rendered: $snap/${base}_slides.html"
  echo "Open both and check that every figure appears before reporting them as done."
}

index_row() {
  local label="$1" dir="$2" snap base pdf html archived d stale
  snap="$(current_snapshot "$dir")"
  archived=0
  if [[ -d "$dir/archive" ]]; then
    for d in "$dir/archive"/${ts_glob}_*/; do
      if [[ -d "$d" ]]; then archived=$((archived + 1)); fi
    done
  fi
  if [[ -z "$snap" ]]; then
    printf '| %s | none | | | %d |\n' "$label" "$archived"
    return 0
  fi
  base="$(basename "$snap")"
  local rel="${snap#"$root"/}"
  pdf="not rendered"; html="not rendered"
  stale=""
  render_is_fresh "$snap" || stale=" (stale render)"
  if [[ -s "$snap/$base.pdf" ]]; then pdf="[PDF]($rel/$base.pdf)$stale"; fi
  if [[ -s "$snap/${base}_slides.html" ]]; then html="[slides]($rel/${base}_slides.html)$stale"; fi
  printf '| %s | [%s](%s/) | %s | %s | %d |\n' "$label" "$base" "$rel" "$pdf" "$html" "$archived"
}

cmd_index() {
  local out="$root/INDEX.md" d
  {
    echo "# Manuscript index"
    echo
    echo "Generated by \`_scripts/manuscripts.sh index\`. Do not edit by hand."
    echo "Each row is the current snapshot of one unit; older snapshots are in its \`archive/\`."
    echo "\`not rendered\` or \`stale render\` means the sources changed after the last render: run \`_scripts/manuscripts.sh render ...\`."
    echo
    echo "| Unit | Current snapshot | Document | Slides | Archived |"
    echo "| --- | --- | --- | --- | --- |"
    index_row "Project manuscript" "$root/manuscript"
    if [[ -d "$root/reports" ]]; then
      for d in "$root/reports"/*/; do
        [[ -d "$d" ]] || continue
        d="${d%/}"
        index_row "Report: $(basename "$d")" "$d"
      done
    fi
  } > "$out"
  echo "Wrote $out"
}

case "${1:-}" in
  new)    shift; cmd_new "$@" ;;
  render) shift; cmd_render "$@" ;;
  index)  cmd_index ;;
  *)      usage ;;
esac
