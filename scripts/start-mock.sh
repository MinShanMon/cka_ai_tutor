#!/usr/bin/env bash
# Set up a mock exam and start its timer. Solutions are never shown here.
#   start-mock.sh sprint-01
#   start-mock.sh mock-01 part-a | part-b | full      (full = both parts, 2 hours, local lab)
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/mock-exams/lib/engine.sh"
[ $# -ge 1 ] || die "usage: start-mock.sh sprint-0N | mock-0N part-a|part-b|full"
NAME="$1"; PART="${2:-}"
PARTS=$(mock_parts "$NAME" "$PART") || die "unknown mock '$*' (see mock-exams/README.md)"
case "$NAME" in sprint-*) MIN=50; W="40 45";; *) if [ "$PART" = full ]; then MIN=120; W="100 110"; else MIN=55; W="45 50"; fi;; esac
[ "$PART" = full ] && [ "$(cka_env)" = sandbox ] && warn "full = 2 hours; a 1-hour sandbox only fits one part"
api_up || die "cluster not reachable"
T0=$(date +%s)

# contexts: simulate exam clusters on this one cluster
cur=$(kubectl config current-context)
[ -s "$CKA_SESSION/mock-orig-context" ] || echo "$cur" > "$CKA_SESSION/mock-orig-context"
orig=$(cat "$CKA_SESSION/mock-orig-context")
cl=$(kubectl config view -o jsonpath="{.contexts[?(@.name==\"$orig\")].context.cluster}")
us=$(kubectl config view -o jsonpath="{.contexts[?(@.name==\"$orig\")].context.user}")
for c in $MOCK_CONTEXTS; do kubectl config set-context "$c" --cluster="$cl" --user="$us" --namespace=default >/dev/null; done

info "setting up $NAME ${PART} (target < 3 min)"
for p in $PARTS; do
  while IFS="$(printf '\t')" read -r n w dom ctx typ args; do
    set -- $args
    if is_deferred "$typ"; then printf '  task %-3s %-14s deferred: run mock-task.sh %s when you get there\n' "$n" "$typ" "$n"; continue; fi
    t=$(date +%s)
    if ( "mt_${typ}_setup" "$@" ) >/dev/null 2>&1; then printf '  task %-3s %-14s ready (%ss)\n' "$n" "$typ" "$(( $(date +%s) - t ))"
    else printf '  task %-3s %-14s %sSETUP FAILED%s (re-run: start-mock.sh %s %s)\n' "$n" "$typ" "$C_RED" "$C_OFF" "$NAME" "$PART"; fi
  done <<EOT
$(tasks "$p")
EOT
done
echo "$NAME|$PART|$(date +%s)" > "$CKA_SESSION/mock-current"
info "setup took $(( $(date +%s) - T0 ))s"
"$CKA_ROOT/scripts/timer.sh" start --label mock --warn "$W" --end "$MIN"
echo
for p in $PARTS; do echo "  Questions: mock-exams/$p/questions.md"; done
echo "  Score when done (or when the timer ends):  score-mock.sh"
echo "  Contexts available: $MOCK_CONTEXTS   (all point at this cluster)"
