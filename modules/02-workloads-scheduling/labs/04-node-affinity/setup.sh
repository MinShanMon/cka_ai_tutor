#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns w04
for l in zone disk; do for n in $(kubectl get nodes -l $l -o name); do kubectl label "$n" $l- >/dev/null; done; done
W1=$(first_worker); W2=$(second_worker)
[ -n "$W1" ] || die "this lab needs at least one worker"
printf '%s\n%s\n' "$W1" "${W2:-$W1}" > "$CKA_SESSION/w04-nodes"
info "worker A: $W1   worker B: ${W2:-$W1 (only one worker: A and B are the same node)}"
