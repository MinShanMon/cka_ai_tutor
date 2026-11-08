#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
q='{.spec.hard'
check_eq "team-quota hard limits" "$(kj -n w07 quota team-quota "$q.requests\.cpu}/$q.requests\.memory}/$q.limits\.cpu}/$q.limits\.memory}/$q.pods}")" "2/2Gi/4/4Gi/10"
l='{.spec.limits[?(@.type=="Container")]'
check_eq "LimitRange default limit" "$(kj -n w07 limitrange container-limits "$l.default.cpu}/$l.default.memory}")" "500m/256Mi"
check_eq "LimitRange default request" "$(kj -n w07 limitrange container-limits "$l.defaultRequest.cpu}/$l.defaultRequest.memory}")" "100m/128Mi"
check_eq "LimitRange max" "$(kj -n w07 limitrange container-limits "$l.max.cpu}/$l.max.memory}")" "1/1Gi"
c='{.spec.template.spec.containers[0].resources'
check_eq "app requests/limits" "$(kj -n w07 deploy app "$c.requests.cpu}/$c.requests.memory}/$c.limits.cpu}/$c.limits.memory}")" "200m/128Mi/400m/256Mi"
check_retry "app 2/2 ready" 60 deploy_ready w07 app 2
check_eq "pod defaults got LimitRange defaults" "$(kj -n w07 pod defaults '{.spec.containers[0].resources.requests.cpu}/{.spec.containers[0].resources.limits.memory}')" "100m/256Mi"
check_eq "pod defaults QoS Burstable" "$(kj -n w07 pod defaults '{.status.qosClass}')" "Burstable"
check_eq "pod guaranteed QoS Guaranteed" "$(kj -n w07 pod guaranteed '{.status.qosClass}')" "Guaranteed"
check "pod huge does not exist" sh -c '! kubectl -n w07 get pod huge'
check_eq "w07-rejected-by.txt" "$(tr -d '[:space:]' < "$CKA_ANS/w07-rejected-by.txt" 2>/dev/null)" "LimitRange"
check_eq "w07-used-cpu.txt" "$(tr -d '[:space:]' < "$CKA_ANS/w07-used-cpu.txt" 2>/dev/null)" "$(kj -n w07 quota team-quota '{.status.used.requests\.cpu}')"
verify_done
