#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
V=$(sed -n 1p "$CKA_SESSION/c11" 2>/dev/null); CP=$(sed -n 3p "$CKA_SESSION/c11" 2>/dev/null); W=$(sed -n 4p "$CKA_SESSION/c11" 2>/dev/null)
[ -n "$V" ] || { fail "run the lab setup first"; verify_done; }
check_retry "API server healthy" 60 api_up
if [ "$V" = none ]; then
  check "kubeadm upgrade plan runs on $CP" nexec "$CP" 'kubeadm upgrade plan >/dev/null 2>&1'
  verify_done
fi
check_eq "$CP: kubeadm version" "$(nexec "$CP" 'kubeadm version -o short' 2>/dev/null | tail -1)" "v$V"
check_eq "$CP: kube-apiserver image tag" "$(kj -n kube-system pod "kube-apiserver-$CP" '{.spec.containers[0].image}' | sed 's/.*://')" "v$V"
check_eq "$CP: kubelet version" "$(kj node "$CP" '{.status.nodeInfo.kubeletVersion}')" "v$V"
check_eq "$CP: kubectl client" "$(nexec "$CP" "kubectl version --client 2>/dev/null | sed -n 's/^Client Version: //p'" 2>/dev/null | tail -1)" "v$V"
check "$CP: kubeadm kubelet kubectl held" nexec "$CP" 'h=$(apt-mark showhold); for p in kubeadm kubelet kubectl; do echo "$h" | grep -qx $p || exit 1; done'
if [ -n "$W" ]; then
  check_eq "$W: kubelet version" "$(kj node "$W" '{.status.nodeInfo.kubeletVersion}')" "v$V"
  check "$W: kubeadm kubelet kubectl held" nexec "$W" 'h=$(apt-mark showhold); for p in kubeadm kubelet kubectl; do echo "$h" | grep -qx $p || exit 1; done'
fi
check "all nodes Ready" sh -c "! kubectl get nodes --no-headers | grep -v ' Ready '"
check "no node left cordoned" sh -c "! kubectl get nodes --no-headers | grep -q SchedulingDisabled"
verify_done
