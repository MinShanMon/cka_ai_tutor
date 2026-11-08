#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
A=$(sed -n 1p "$CKA_SESSION/w04-nodes" 2>/dev/null); B=$(sed -n 2p "$CKA_SESSION/w04-nodes" 2>/dev/null)
check_eq "worker A labelled zone=east" "$(kj node "$A" '{.metadata.labels.zone}')" "east"
check_eq "worker B labelled disk=ssd" "$(kj node "$B" '{.metadata.labels.disk}')" "ssd"
check_eq "east-only uses nodeSelector zone=east" "$(kj -n w04 pod east-only '{.spec.nodeSelector.zone}')" "east"
check_retry "east-only Running on worker A" 60 sh -c "[ \"\$(kubectl -n w04 get pod east-only -o jsonpath='{.status.phase}/{.spec.nodeName}')\" = 'Running/$A' ]"
na='{.spec.template.spec.affinity.nodeAffinity'
check_eq "fast: required disk In [ssd nvme]" "$(kj -n w04 deploy fast "$na.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[0].matchExpressions[0].key} $na.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[0].matchExpressions[0].operator} $na.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[0].matchExpressions[0].values[*]}")" "disk In ssd nvme"
check_eq "fast: preferred weight 50 zone In east" "$(kj -n w04 deploy fast "$na.preferredDuringSchedulingIgnoredDuringExecution[0].weight} $na.preferredDuringSchedulingIgnoredDuringExecution[0].preference.matchExpressions[0].key} $na.preferredDuringSchedulingIgnoredDuringExecution[0].preference.matchExpressions[0].values[*]}")" "50 zone east"
check_retry "fast 2/2 ready, all on disk=ssd nodes" 60 sh -c "[ \"\$(kubectl -n w04 get deploy fast -o jsonpath='{.status.readyReplicas}')\" = 2 ] && [ \"\$(kubectl -n w04 get pods -l app=fast -o jsonpath='{.items[*].spec.nodeName}' | tr ' ' '\n' | sort -u)\" = '$B' ]"
check_eq "spread: anti-affinity on kubernetes.io/hostname" "$(kj -n w04 deploy spread '{.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[0].topologyKey}')" "kubernetes.io/hostname"
check_retry "spread 2/2 ready" 60 deploy_ready w04 spread 2
check_eq "spread replicas on 2 different nodes" "$(kj -n w04 pods -l app=spread '{.items[*].spec.nodeName}' | tr ' ' '\n' | sort -u | grep -c .)" "2"
verify_done
