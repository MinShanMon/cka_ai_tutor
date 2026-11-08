#!/usr/bin/env bash
# Grade the running mock (partial credit per task), print per-task + domain results, then reset
# anything the mock broke and restore your kubectl context.
#   score-mock.sh [--no-reset] [--cleanup]   (--cleanup also deletes all lab/mock namespaces)
set -uo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/mock-exams/lib/engine.sh"
RESET=1; CLEAN=0
for a in "$@"; do case "$a" in --no-reset) RESET=0;; --cleanup) CLEAN=1;; esac; done
[ -s "$CKA_SESSION/mock-current" ] || die "no mock running (start-mock.sh first)"
IFS='|' read -r NAME PART START < "$CKA_SESSION/mock-current"
"$CKA_ROOT/scripts/timer.sh" stop >/dev/null 2>&1 || true
el=$(( ($(date +%s) - START) / 60 ))
total=0; dsum=""; out=$(mktemp); trap 'rm -f "$out"' EXIT
parts=$(mock_parts "$NAME" "$PART"); np=$(echo "$parts" | grep -c .)
printf '\n%sScoring %s %s%s  (%s min used)\n\n' "$C_BLD" "$NAME" "$PART" "$C_OFF" "$el"
printf '  %-8s %-4s %-5s %-24s %-15s %s\n' PART TASK WT DOMAIN TYPE RESULT
for p in $parts; do
  while IFS="$(printf '\t')" read -r n w dom ctx typ args; do
    set -- $args
    res=$( ( "mt_${typ}_verify" "$@" ) 2>/dev/null ); ok=$(echo "$res" | grep -c '^.*PASS' || true); bad=$(echo "$res" | grep -c '^.*FAIL' || true)
    tot=$((ok+bad)); [ "$tot" -gt 0 ] || tot=1
    pts=$(awk -v w="$w" -v o="$ok" -v t="$tot" -v np="$np" 'BEGIN{printf "%.2f", w*o/t/np}')
    total=$(awk -v a="$total" -v b="$pts" 'BEGIN{print a+b}')
    echo "$dom $w $pts $np" >> "$out"
    mark="${C_GRN}PASS${C_OFF}"; [ "$ok" -lt "$tot" ] && mark="${C_RED}${ok}/${tot}${C_OFF}"; [ "$ok" = 0 ] && mark="${C_RED}FAIL${C_OFF}"
    printf '  %-8s %-4s %-5s %-24s %-15s %s\n' "$(basename "$p")" "$n" "$w%" "$(domain_name "$dom")" "$typ" "$mark"
    [ "$ok" -lt "$tot" ] && echo "$res" | grep FAIL | sed 's/^/             /'
  done <<EOT
$(tasks "$p")
EOT
done
score=$(awk -v t="$total" 'BEGIN{printf "%.0f", t}')
verdict=FAIL; [ "$score" -ge "$PASS_MARK" ] && verdict=PASS
doms=$(awk '{w[$1]+=$2/$4; p[$1]+=$3} END{for(d in w) printf "%s=%.0f;", d, 100*p[d]/w[d]}' "$out" | tr ';' '\n' | sort | while IFS='=' read -r d v; do [ -n "$d" ] && printf '%s=%s; ' "$(domain_name "$d")" "$v"; done)
echo
printf '%sSCORE: %s/100  ->  %s%s   (pass mark %s)\n' "$C_BLD" "$score" "$verdict" "$C_OFF" "$PASS_MARK"
echo "Domain scores (% of domain points): $doms"
echo "$NAME $PART|$score|$verdict|$doms" >> "$CKA_SESSION/mock"

if [ "$RESET" = 1 ]; then
  info "resetting what the mock changed on nodes / cluster components"
  for p in $parts; do
    while IFS="$(printf '\t')" read -r n w dom ctx typ args; do
      set -- $args; has_fn "mt_${typ}_reset" && ( "mt_${typ}_reset" "$@" ) >/dev/null 2>&1
    done <<EOT
$(tasks "$p")
EOT
  done
fi
orig=$(cat "$CKA_SESSION/mock-orig-context" 2>/dev/null || true)
[ -n "$orig" ] && kubectl config use-context "$orig" >/dev/null 2>&1 && info "context restored: $orig"
for c in $MOCK_CONTEXTS; do kubectl config delete-context "$c" >/dev/null 2>&1 || true; done
rm -f "$CKA_SESSION/mock-orig-context" "$CKA_SESSION/mock-current"
if [ "$CLEAN" = 1 ]; then kubectl delete ns -l cka-tutor=lab --wait=false >/dev/null 2>&1 && info "lab/mock namespaces deleting"; fi
for p in $parts; do echo "Solutions: mock-exams/solutions/$(echo "$p" | tr '/' '-').md"; done
