#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kj gatewayclass traefik '{.spec.controllerName}' > "$CKA_ANS/n07-controller.txt"
kubectl label ns n07 gateway-access=yes --overwrite >/dev/null
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | kubectl apply -f - >/dev/null
