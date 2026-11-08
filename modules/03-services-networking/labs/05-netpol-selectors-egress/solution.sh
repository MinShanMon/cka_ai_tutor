#!/usr/bin/env bash
set -euo pipefail
kubectl label ns n05-mon team=monitoring --overwrite >/dev/null
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | kubectl apply -f - >/dev/null
