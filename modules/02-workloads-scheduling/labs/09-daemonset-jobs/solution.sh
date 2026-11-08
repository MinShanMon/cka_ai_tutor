#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | sed "s#busybox:1.37#$IMG_BUSYBOX#" | kubectl apply -f - >/dev/null
kubectl -n w09 create job reporter-manual --from=cronjob/reporter >/dev/null
kubectl -n w09 wait --for=condition=Complete job/batch job/reporter-manual --timeout=150s >/dev/null
