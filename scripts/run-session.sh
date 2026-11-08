#!/usr/bin/env bash
# Work through a session pack (sessions/NN-*.md), one lab at a time.
#   run-session.sh 03        start pack 03: show the plan, set up its first lab
#   run-session.sh next      set up the next lab of the current pack
#   run-session.sh status    labs in the current pack and their results
#   run-session.sh list      all packs
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"
TAB="$(printf '\t')"

pack_labs() { labs_tsv | awk -F'\t' -v s="$1" '$1==s'; }
show_pack() {
  local p="$1" total=0 f
  f=$(ls "$CKA_ROOT/sessions/$p"-*.md 2>/dev/null | head -1)
  printf '%sSession pack %s%s  %s\n' "$C_BLD" "$p" "$C_OFF" "$( [ -n "$f" ] && head -1 "$f" | sed 's/^# *//')"
  while IFS="$TAB" read -r s key min dom d title; do
    total=$((total+min))
    r=$(grep "^$key|" "$CKA_SESSION/results" 2>/dev/null | tail -1 | cut -d'|' -f2 || true)
    printf '  %-48s %3s min  %-4s %s\n' "$key" "$min" "${r:--}" "$( [ "$d" = y ] && echo '[destructive, last]')"
  done <<EOT
$(pack_labs "$p")
EOT
  echo "  total lab time: $total min (+ ~4 min bootstrap/end-session)"
}
start_lab() { local key="$1"; "$CKA_ROOT/scripts/run-lab.sh" "${key%%/*}" "${key#*/}"; }

case "${1:-status}" in
  list)
    for f in "$CKA_ROOT"/sessions/[0-9]*.md; do printf '%s  %s\n' "$(basename "$f" .md)" "$(head -1 "$f" | sed 's/^# *//')"; done ;;
  next)
    [ -s "$CKA_SESSION/pack" ] || die "no pack started. Use: run-session.sh <NN>"
    p=$(cat "$CKA_SESSION/pack")
    key=$(pack_labs "$p" | cut -f2 | while read -r k; do grep -qxF "$k" "$CKA_SESSION/attempted" || { echo "$k"; break; }; done)
    [ -n "$key" ] || { info "all labs in pack $p attempted. Run: end-session.sh"; exit 0; }
    start_lab "$key" ;;
  status)
    [ -s "$CKA_SESSION/pack" ] || die "no pack started. Use: run-session.sh <NN>  (list: run-session.sh list)"
    show_pack "$(cat "$CKA_SESSION/pack")" ;;
  [0-9]|[0-9][0-9])
    p=$(printf '%02d' "$((10#$1))")
    [ -n "$(pack_labs "$p")" ] || die "no pack $p (see run-session.sh list)"
    echo "$p" > "$CKA_SESSION/pack"
    show_pack "$p"; echo
    start_lab "$(pack_labs "$p" | head -1 | cut -f2)"
    echo; echo "after verifying:  run-session.sh next" ;;
  *) die "usage: run-session.sh <NN>|next|status|list" ;;
esac
