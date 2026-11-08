#!/usr/bin/env bash
set -euo pipefail
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | kubectl apply -f - >/dev/null
kubectl -n n08 delete ingress legacy >/dev/null
