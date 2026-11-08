#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | sed "s#busybox:1.37#$IMG_BUSYBOX#" | kubectl apply -f - >/dev/null
kubectl patch sc growable -p '{"allowVolumeExpansion":true}' >/dev/null
kubectl -n s03 patch pvc grow -p '{"spec":{"resources":{"requests":{"storage":"200Mi"}}}}' >/dev/null
kubectl -n s03 wait --for=condition=Ready pod/shared pod/bundle --timeout=90s >/dev/null
