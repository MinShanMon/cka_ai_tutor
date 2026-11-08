#!/usr/bin/env bash
# Set up a deferred mock task (🔧 in questions.md) when you reach it.
#   mock-task.sh <task-number> [part-a|part-b]   (part only needed for a full mock)
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/mock-exams/lib/engine.sh"
[ -s "$CKA_SESSION/mock-current" ] || die "no mock running (start-mock.sh first)"
IFS='|' read -r NAME PART _ < "$CKA_SESSION/mock-current"
[ "$PART" = full ] && PART="${2:-}" && [ -n "$PART" ] || true
P=$(mock_parts "$NAME" "${PART:-}" | head -1); [ -n "$P" ] || die "for a full mock pass the part: mock-task.sh $1 part-a|part-b"
row=$(tasks "$P" | awk -F'\t' -v n="$1" '$1==n'); [ -n "$row" ] || die "no task $1 in $P"
typ=$(echo "$row" | cut -f5); args=$(echo "$row" | cut -f6); set -- $args
info "setting up task $(echo "$row" | cut -f1) ($typ)"; "mt_${typ}_setup" "$@"; info "ready"
