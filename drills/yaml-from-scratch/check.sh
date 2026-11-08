#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../.." && pwd)/scripts/lib.sh"
s=$(cat "$CKA_SESSION/yaml-start" 2>/dev/null || date +%s); t=$(( $(date +%s) - s ))
check_eq "1 netpol db-ingress" "$(kj -n yaml netpol db-ingress '{.spec.podSelector.matchLabels.app}/{.spec.ingress[0].from[0].podSelector.matchLabels.app}/{.spec.ingress[0].ports[0].port}')" "db/api/5432"
check_eq "2 pv-y" "$(kj pv pv-y '{.spec.capacity.storage}/{.spec.accessModes[0]}/{.spec.persistentVolumeReclaimPolicy}/{.spec.storageClassName}/{.spec.hostPath.path}')" "1Gi/ReadWriteOnce/Retain/manual//mnt/pv-y"
check_eq "3 pvc-y bound to pv-y" "$(kj -n yaml pvc pvc-y '{.spec.volumeName}/{.status.phase}')" "pv-y/Bound"
check_eq "4 hpa web" "$(kj -n yaml hpa web '{.spec.minReplicas}/{.spec.maxReplicas}/{.spec.metrics[0].resource.target.averageUtilization}')" "2/5/60"
check_eq "5 ingress tls-ing" "$(kj -n yaml ingress tls-ing '{.spec.ingressClassName}/{.spec.rules[0].host}/{.spec.tls[0].secretName}')" "traefik/secure.cka.test/web-tls"
echo "time: $((t/60))m $((t%60))s (target 6m)"
verify_done
