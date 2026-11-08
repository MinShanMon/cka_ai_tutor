#!/usr/bin/env bash
# Summarise this session: re-verify attempted labs, add mock score, list weak domains.
# Local: appends to tutor/progress.md. Sandbox: prints it for you to copy to your Mac.
#   end-session.sh [--no-reverify]
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"
REVERIFY=1; [ "${1:-}" = "--no-reverify" ] && REVERIFY=0
ENV=$(cka_env)
start=$(cat "$CKA_SESSION/start" 2>/dev/null || date +%s)
mins=$(( ($(date +%s) - start) / 60 ))
pack=$(cat "$CKA_SESSION/pack" 2>/dev/null || echo "-")
out=$(mktemp); weak=$(mktemp); trap 'rm -f "$out" "$weak"' EXIT

{
  echo "### $(date '+%Y-%m-%d %H:%M') · $ENV · pack $pack · ${mins} min"
  echo
  if [ -s "$CKA_SESSION/attempted" ]; then
    echo "| Lab | Domain | Result | Checks | Hints |"
    echo "|---|---|---|---|---|"
    while read -r key; do
      [ -n "$key" ] || continue
      dom=$(domain_of "$key")
      last=$(grep "^$key|" "$CKA_SESSION/results" 2>/dev/null | tail -1 || true)
      best=$(grep "^$key|PASS|" "$CKA_SESSION/results" 2>/dev/null | tail -1 || true)
      res=$(echo "$last" | cut -d'|' -f2); sc=$(echo "$last" | cut -d'|' -f3)
      if [ -n "$best" ]; then res=PASS; sc=$(echo "$best" | cut -d'|' -f3)
      elif [ "$REVERIFY" = 1 ]; then
        set +e; vo=$("$CKA_ROOT/modules/${key%%/*}/labs/${key#*/}/verify.sh" 2>&1); rc=$?; set -e
        sc=$(echo "$vo" | sed -n 's/.*RESULT: [A-Z]* (\([0-9]*\/[0-9]*\)).*/\1/p' | tail -1)
        res=FAIL; [ $rc -eq 0 ] && res=PASS
      fi
      [ -n "$res" ] || res="NOT VERIFIED"
      h=$(grep -c "^$key hint" "$CKA_SESSION/hints" 2>/dev/null || true)
      echo "| $key | $dom | $res | ${sc:--} | ${h:-0} |"
      [ "$res" = PASS ] || echo "$dom" >> "$weak"
    done < "$CKA_SESSION/attempted"
  else
    echo "_No labs attempted._"
  fi
  if [ -s "$CKA_SESSION/mock" ]; then
    echo
    while IFS='|' read -r name score passfail domains; do
      echo "**Mock $name:** $score/100 ($passfail). Domain scores: $domains"
      echo "$domains" | tr ';' '\n' | awk -F= '$2+0<66 {gsub(/^ +/,"",$1); print $1}' >> "$weak"
    done < "$CKA_SESSION/mock"
  fi
  echo
  w=$(sort "$weak" | uniq -c | sort -rn | awk '{$1=""; sub(/^ /,""); print}' | paste -sd ',' - | sed 's/,/, /g')
  echo "**Weak domains:** ${w:-none this session}"
  echo
} > "$out"

echo; cat "$out"
if [ "$ENV" = sandbox ]; then
  echo "------------------------------------------------------------------"
  echo "SANDBOX: copy everything from '###' above into tutor/progress.md on your Mac."
else
  f="$CKA_ROOT/tutor/progress.md"
  if [ -w "$f" ]; then
    awk -v marker='<!-- sessions -->' -v bf="$out" '{print} $0==marker{print ""; while ((getline l < bf) > 0) print l}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
    info "appended to tutor/progress.md (newest first)"
  else warn "tutor/progress.md not writable from here; copy the summary manually"; fi
fi
