#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
A=$(sed -n 1p "$CKA_SESSION/w04-nodes"); B=$(sed -n 2p "$CKA_SESSION/w04-nodes")
kubectl label node "$A" zone=east --overwrite >/dev/null; kubectl label node "$B" disk=ssd --overwrite >/dev/null
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | kubectl apply -f - >/dev/null
wait_deploy w04 fast; wait_deploy w04 spread
