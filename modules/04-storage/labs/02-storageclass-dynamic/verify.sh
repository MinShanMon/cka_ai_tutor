#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "sc fast spec" "$(kj sc fast '{.provisioner}/{.reclaimPolicy}/{.volumeBindingMode}/{.allowVolumeExpansion}')" "rancher.io/local-path/Delete/WaitForFirstConsumer/true"
defaults=$(kubectl get sc -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | grep '=true$' | cut -d= -f1 | tr '\n' ' ')
check_eq "fast is the only default StorageClass" "$defaults" "fast "
check_eq "auto-claim got class fast" "$(kj -n s02 pvc auto-claim '{.spec.storageClassName}')" "fast"
check_retry "auto-claim Bound" 60 sh -c "[ \"\$(kubectl -n s02 get pvc auto-claim -o jsonpath='{.status.phase}')\" = Bound ]"
check_retry "pod app Running" 60 sh -c "[ \"\$(kubectl -n s02 get pod app -o jsonpath='{.status.phase}')\" = Running ]"
pv=$(kj -n s02 pvc auto-claim '{.spec.volumeName}')
check_eq "s02-pv.txt" "$(tr -d '[:space:]' < "$CKA_ANS/s02-pv.txt" 2>/dev/null)" "$pv"
check_eq "dynamic PV reclaim policy Delete" "$(kj pv "$pv" '{.spec.persistentVolumeReclaimPolicy}')" "Delete"
verify_done
