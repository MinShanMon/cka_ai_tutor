#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t13-node" 2>/dev/null || control_plane_node)
rdy() { [ "$(kj -n kube-system pod "$1-$CP" '{.status.conditions[?(@.type=="Ready")].status}')" = True ]; }
check_retry "kube-scheduler Ready" 90 rdy kube-scheduler
check_retry "kube-controller-manager Ready" 90 rdy kube-controller-manager
check "scheduler manifest uses scheduler.conf" nexec "$CP" 'grep -qE -- "--kubeconfig=/etc/kubernetes/scheduler.conf$" /etc/kubernetes/manifests/kube-scheduler.yaml'
check_retry "t13/web 2/2 ready" 90 deploy_ready t13 web 2
check_eq "answer file" "$(tr -d '[:space:]' < "$CKA_ANS/t13-component.txt" 2>/dev/null)" "kube-controller-manager"
verify_done
