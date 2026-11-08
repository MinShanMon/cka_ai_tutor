#!/usr/bin/env bash
# Set up a lab and show its task.
#   run-lab.sh <module> <lab>     e.g. run-lab.sh 05 03   |  run-lab.sh 05-troubleshooting 03
#   run-lab.sh list               all labs with minutes and session pack
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"

if [ "${1:-}" = "list" ] || [ $# -lt 2 ]; then
  printf '%-4s %-48s %4s  %s\n' PACK LAB MIN TITLE
  labs_tsv | while IFS="$(printf '\t')" read -r s key min dom d title; do
    [ "$d" = y ] && title="$title  [destructive]"
    printf '%-4s %-48s %4s  %s\n' "$s" "$key" "$min" "$title"
  done
  [ $# -lt 2 ] && [ "${1:-}" != list ] && echo && echo "usage: run-lab.sh <module> <lab>"
  exit 0
fi

LAB=$(resolve_lab "$1" "$2"); KEY=$(lab_key "$LAB"); DIR="$CKA_ROOT/$LAB"
[ -x "$DIR/setup.sh" ] || die "$LAB/setup.sh missing or not executable"
row=$(labs_tsv | awk -F'\t' -v k="$KEY" '$2==k')
min=$(echo "$row" | cut -f3); title=$(echo "$row" | cut -f6)

echo; printf '%s%s%s  (%s min)\n' "$C_BLD" "${title:-$KEY}" "$C_OFF" "${min:-?}"
if [ -f "$DIR/reset.sh" ]; then
  warn "DESTRUCTIVE lab: it breaks the cluster on purpose. If you get stuck: reset-lab.sh $1 $2"
  is_local && echo "      Local tip: take a snapshot first if you have none (local-lab/snapshot.sh)."
fi
info "setting up $KEY ..."
t0=$(date +%s)
"$DIR/setup.sh"
info "setup done in $(( $(date +%s) - t0 ))s"
grep -qxF "$KEY" "$CKA_SESSION/attempted" 2>/dev/null || echo "$KEY" >> "$CKA_SESSION/attempted"
echo "$KEY $(date +%s)" > "$CKA_SESSION/current"
echo; cat "$DIR/task.md"; echo
echo "----"
echo "verify:  verify-lab.sh $1 $2      hints: hint.sh $1 $2 1|2|3      solution: $LAB/solution.md"
