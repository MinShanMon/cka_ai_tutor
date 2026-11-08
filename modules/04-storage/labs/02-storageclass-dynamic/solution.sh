#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
for sc in $(kubectl get sc -o name | grep -v '/fast$'); do
  kubectl patch "$sc" -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}' >/dev/null
done
sed -n '/^```yaml/,/^```$/p' "$(dirname "$0")/solution.md" | sed '1d;$d' | sed "s#busybox:1.37#$IMG_BUSYBOX#" | kubectl apply -f - >/dev/null
kubectl -n s02 wait --for=condition=Ready pod/app --timeout=120s >/dev/null
kj -n s02 pvc auto-claim '{.spec.volumeName}' > "$CKA_ANS/s02-pv.txt"
