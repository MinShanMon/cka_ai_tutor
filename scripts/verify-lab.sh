#!/usr/bin/env bash
# Check a lab against real cluster state and record the result for end-session.sh.
#   verify-lab.sh <module> <lab>     (no args: the lab you set up last)
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"
if [ $# -lt 2 ]; then
  [ -s "$CKA_SESSION/current" ] || die "usage: verify-lab.sh <module> <lab>"
  KEY=$(cut -d' ' -f1 "$CKA_SESSION/current"); LAB="modules/${KEY%%/*}/labs/${KEY#*/}"
else
  LAB=$(resolve_lab "$1" "$2"); KEY=$(lab_key "$LAB")
fi
set +e
out=$("$CKA_ROOT/$LAB/verify.sh" 2>&1); rc=$?
set -e
echo "$out"
score=$(echo "$out" | sed -n 's/.*RESULT: [A-Z]* (\([0-9]*\/[0-9]*\)).*/\1/p' | tail -1)
res=FAIL; [ $rc -eq 0 ] && res=PASS
echo "$KEY|$res|${score:-0/0}|$(date +%s)" >> "$CKA_SESSION/results"
grep -qxF "$KEY" "$CKA_SESSION/attempted" 2>/dev/null || echo "$KEY" >> "$CKA_SESSION/attempted"
exit $rc
