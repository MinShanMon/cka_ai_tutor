#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(cat "$CKA_SESSION/c08-node" 2>/dev/null || second_worker)
"$(cd "$(dirname "$0")" && pwd)/rejoin.sh" "$N"
kubectl uncordon "$N" >/dev/null 2>&1 || true
info "$N is back"
