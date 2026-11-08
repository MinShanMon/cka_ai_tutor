#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node)
a() { tr -d '[:space:]' < "$CKA_ANS/$1" 2>/dev/null; }
na() { nexec "$CP" "cat /root/cka-answers/$1 2>/dev/null" 2>/dev/null | tr -d '[:space:]'; }
check_eq "c06-runtime.txt" "$(a c06-runtime.txt)" "$(kj node "$CP" '{.status.nodeInfo.containerRuntimeVersion}')"
check_eq "c06-pod-cidr.txt" "$(a c06-pod-cidr.txt)" "$(kj -n kube-system cm kubeadm-config '{.data.ClusterConfiguration}' | awk '/podSubnet/{print $2}')"
check_eq "c06-csidrivers.txt" "$(a c06-csidrivers.txt)" "$(kubectl get csidrivers --no-headers 2>/dev/null | grep -c .)"
truth=$(nexec "$CP" - 2>/dev/null <<'SH' | tr -d '[:space:]'
ep=$(awk '/containerRuntimeEndpoint:/{print $2}' /var/lib/kubelet/config.yaml)
[ -n "$ep" ] || ep=$(grep -o 'container-runtime-endpoint=[^ "]*' /var/lib/kubelet/kubeadm-flags.env | cut -d= -f2)
echo "$ep"
SH
)
got=$(na c06-cri-socket.txt)
norm() { echo "$1" | sed 's#^unix://##; s#^/var/run/#/run/#'; }
check_eq "node: c06-cri-socket.txt" "$(norm "$got")" "$(norm "$truth")"
cni=$(nexec "$CP" 'ls /etc/cni/net.d/ | sort | head -1' 2>/dev/null | tr -d '[:space:]')
check_eq "node: c06-cni.txt" "$(na c06-cni.txt)" "$cni"
ptype=$(nexec "$CP" - 2>/dev/null <<'SH' | tr -d '[:space:]'
f=$(ls /etc/cni/net.d/ | sort | head -1)
grep -m1 '"type"' "/etc/cni/net.d/$f" | sed 's/.*"type": *"\([^"]*\)".*/\1/'
SH
)
check_eq "node: c06-cni-plugin.txt" "$(na c06-cni-plugin.txt)" "$ptype"
verify_done
