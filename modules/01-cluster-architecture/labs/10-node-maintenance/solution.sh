#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(cat "$CKA_SESSION/c10-node")
kubectl drain "$N" --ignore-daemonsets --delete-emptydir-data --force --timeout=180s >/dev/null 2>&1
kubectl uncordon "$N" >/dev/null
wait_deploy c10 web 120; wait_deploy c10 cache 120
