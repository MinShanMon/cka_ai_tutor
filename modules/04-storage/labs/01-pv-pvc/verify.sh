#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "pv-data spec" "$(kj pv pv-data '{.spec.capacity.storage}/{.spec.accessModes[0]}/{.spec.persistentVolumeReclaimPolicy}/{.spec.storageClassName}/{.spec.hostPath.path}')" "1Gi/ReadWriteOnce/Retain/manual//mnt/cka-s01/data"
check_eq "pv-shared spec" "$(kj pv pv-shared '{.spec.capacity.storage}/{.spec.accessModes[0]}/{.spec.persistentVolumeReclaimPolicy}/{.spec.storageClassName}')" "2Gi/ReadWriteMany/Retain/manual"
check_eq "shared-claim Bound to pv-shared" "$(kj -n s01 pvc shared-claim '{.status.phase}/{.spec.volumeName}')" "Bound/pv-shared"
check_retry "pod reader Running with /shared" 60 sh -c "kubectl -n s01 exec reader -- sh -c 'mount | grep -q /shared'"
check "pod writer and pvc data-claim deleted" sh -c '! kubectl -n s01 get pod writer && ! kubectl -n s01 get pvc data-claim'
check_eq "s01-phase.txt" "$(tr -d '[:space:]' < "$CKA_ANS/s01-phase.txt" 2>/dev/null)" "Released"
check_eq "pv-data Available again (no claimRef)" "$(kj pv pv-data '{.status.phase}/{.spec.claimRef.name}')" "Available/"
check_eq "decoy pv-small never bound" "$(kj pv pv-small '{.status.phase}')" "Available"
verify_done
