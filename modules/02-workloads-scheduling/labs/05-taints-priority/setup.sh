#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(first_worker); [ -n "$W" ] || die "this lab needs a worker"
echo "$W" > "$CKA_SESSION/w05-node"
kubectl taint node "$W" dedicated- >/dev/null 2>&1 || true
kubectl delete priorityclass high-priority low-priority --ignore-not-found >/dev/null
reset_ns w05
rm -f "$CKA_ANS/w05-evicted.txt" "$CKA_ANS/w05-effect.txt"
info "worker for this lab: $W"
