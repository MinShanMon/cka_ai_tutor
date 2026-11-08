#!/usr/bin/env bash
# DESTRUCTIVE: stops and disables kubelet AND containerd on the first worker.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(first_worker); [ -n "$W" ] || die "this lab needs at least one worker node"
reset_ns t10
nexec "$W" 'systemctl disable --now kubelet >/dev/null 2>&1; systemctl disable --now containerd >/dev/null 2>&1; true'
kubectl -n t10 run pinned --image="$IMG_NGINX" --overrides="{\"spec\":{\"nodeName\":\"$W\"}}" >/dev/null
info "waiting for $W to become NotReady (up to 90s)"
wait_for 90 sh -c "[ \"\$(kubectl get node $W -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" != True ]" || warn "node still Ready; it will flip shortly"
echo "$W" > "$CKA_SESSION/t10-node"
info "node $W is broken. If you get stuck: reset-lab.sh 05 10"
