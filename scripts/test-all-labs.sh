#!/usr/bin/env bash
# Self-test: for each lab run setup -> solution.sh -> verify, time it, and repair after destructive labs.
#   test-all-labs.sh [--only <pattern>] [--restore-snapshot] [--out file.md]
#   --restore-snapshot : after each destructive lab, restore the clean VM snapshot (local-mac only)
set -uo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"
ONLY=""; SNAP=0; OUT="$CKA_STATE/lab-test-$(date +%Y%m%d-%H%M).md"
while [ $# -gt 0 ]; do case "$1" in --only) ONLY="$2"; shift 2;; --restore-snapshot) SNAP=1; shift;; --out) OUT="$2"; shift 2;; *) die "unknown $1";; esac; done
echo "| Lab | Result | Checks | Time | Budget | Notes |" > "$OUT"; echo "|---|---|---|---|---|---|" >> "$OUT"
labs_tsv | while IFS="$(printf '\t')" read -r s key min dom d title; do
  [ -n "$ONLY" ] && ! echo "$key" | grep -q -- "$ONLY" && continue
  dir="$CKA_ROOT/modules/${key%%/*}/labs/${key#*/}"; log="$CKA_STATE/lab-test-logs/${key//\//_}.log"; mkdir -p "$(dirname "$log")"
  info "[$s] $key"
  t0=$(date +%s); note=""
  { "$dir/setup.sh" && "$dir/solution.sh"; } >"$log" 2>&1 || note="setup/solution exit $?"
  vout=$("$dir/verify.sh" 2>&1); rc=$?; echo "$vout" >> "$log"
  t=$(( $(date +%s) - t0 ))
  sc=$(echo "$vout" | sed -n 's/.*RESULT: [A-Z]* (\([0-9]*\/[0-9]*\)).*/\1/p' | tail -1)
  res=FAIL; [ $rc -eq 0 ] && res=PASS
  [ $res = FAIL ] && note="$note $(echo "$vout" | grep FAIL | grep -v RESULT | head -2 | sed 's/.*FAIL[^:]*: //' | tr '\n' ';')"
  if [ "$d" = y ]; then
    if [ $SNAP = 1 ] && [ "$(cka_env)" = local-mac ]; then "$CKA_ROOT/local-lab/restore.sh" >>"$log" 2>&1 || note="$note restore failed"
    elif [ -x "$dir/reset.sh" ]; then "$dir/reset.sh" >>"$log" 2>&1 || note="$note reset failed"; fi
  fi
  printf '| %s | %s | %s | %dm%02ds | %s min | %s |\n' "$key" "$res" "${sc:-?}" $((t/60)) $((t%60)) "$min" "$note" >> "$OUT"
  printf '    %s %s in %ss\n' "$res" "${sc:-?}" "$t"
done
echo; cat "$OUT"; echo; info "report: $OUT   logs: $CKA_STATE/lab-test-logs/"
