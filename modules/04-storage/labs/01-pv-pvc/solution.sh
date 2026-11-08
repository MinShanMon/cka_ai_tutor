#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | sed "s#busybox:1.37#$IMG_BUSYBOX#" | kubectl apply -f - >/dev/null
kubectl -n s01 wait --for=condition=Ready pod/writer pod/reader --timeout=90s >/dev/null
kubectl -n s01 delete pod writer --wait=true >/dev/null; kubectl -n s01 delete pvc data-claim --wait=true >/dev/null
wait_for 30 sh -c "[ \"\$(kubectl get pv pv-data -o jsonpath='{.status.phase}')\" = Released ]"
kj pv pv-data '{.status.phase}' > "$CKA_ANS/s01-phase.txt"
kubectl patch pv pv-data -p '{"spec":{"claimRef":null}}' >/dev/null
