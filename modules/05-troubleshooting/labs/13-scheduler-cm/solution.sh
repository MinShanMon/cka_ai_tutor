#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(cat "$CKA_SESSION/t13-node" 2>/dev/null || control_plane_node)
nexec "$CP" "sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.config#--kubeconfig=/etc/kubernetes/scheduler.conf#' /etc/kubernetes/manifests/kube-scheduler.yaml; sed -i 's#kube-controller-manger#kube-controller-manager#' /etc/kubernetes/manifests/kube-controller-manager.yaml"
echo kube-controller-manager > "$CKA_ANS/t13-component.txt"
wait_for 240 deploy_ready t13 web
