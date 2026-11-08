#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
check_eq "quota compute unchanged" "$(kj -n t06 quota compute '{.spec.hard.requests\.cpu}/{.spec.hard.pods}/{.spec.hard.limits\.memory}')" "1/10/2Gi"
lr='{.spec.limits[?(@.type=="Container")]'
check_eq "LimitRange defaults: defaultRequest cpu 100m" "$(kj -n t06 limitrange defaults "$lr.defaultRequest.cpu}")" "100m"
check_eq "LimitRange defaults: defaultRequest memory 64Mi" "$(kj -n t06 limitrange defaults "$lr.defaultRequest.memory}")" "64Mi"
check_eq "LimitRange defaults: default limit memory 128Mi" "$(kj -n t06 limitrange defaults "$lr.default.memory}")" "128Mi"
check_eq "batch cpu request 150m" "$(kj -n t06 deploy batch '{.spec.template.spec.containers[0].resources.requests.cpu}')" "150m"
check_retry "batch 5/5 ready" 60 deploy_ready t06 batch 5
check_retry "report 1/1 ready" 60 deploy_ready t06 report 1
check_eq "answer file" "$(tr -d '[:space:]' < "$CKA_ANS/t06-quota.txt" 2>/dev/null)" "requests.cpu"
verify_done
