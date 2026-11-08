#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/c07-node" 2>/dev/null || first_worker); CP=$(control_plane_node)
st=$(nexec "$W" - 2>/dev/null <<'SH'
m=$(cat /etc/modules-load.d/k8s.conf 2>/dev/null)
echo "$m" | grep -qx overlay && echo "$m" | grep -qx br_netfilter && echo MODFILE
lsmod | grep -q '^br_netfilter' && lsmod | grep -q '^overlay' && echo LOADED
s=$(cat /etc/sysctl.d/k8s.conf 2>/dev/null | tr -d ' ')
echo "$s" | grep -qx 'net.bridge.bridge-nf-call-iptables=1' && echo "$s" | grep -qx 'net.bridge.bridge-nf-call-ip6tables=1' && echo "$s" | grep -qx 'net.ipv4.ip_forward=1' && echo SYSFILE
[ "$(sysctl -n net.ipv4.ip_forward)" = 1 ] && [ "$(sysctl -n net.bridge.bridge-nf-call-iptables)" = 1 ] && echo SYSRUN
[ -z "$(swapon --show)" ] && echo SWAPOFF
grep -vE '^[[:space:]]*#' /etc/fstab | grep -qE '[[:space:]]swap[[:space:]]' || echo FSTAB
SH
)
for k in MODFILE LOADED SYSFILE SYSRUN SWAPOFF FSTAB; do
  case $k in MODFILE) d="/etc/modules-load.d/k8s.conf lists overlay + br_netfilter";; LOADED) d="modules loaded";;
    SYSFILE) d="/etc/sysctl.d/k8s.conf has the 3 settings";; SYSRUN) d="sysctl values active";;
    SWAPOFF) d="swap off";; FSTAB) d="no active swap line in /etc/fstab";; esac
  check "$W: $d" sh -c "echo '$st' | grep -qx $k"
done
members=$(nexec "$CP" 'etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key member list' 2>/dev/null | grep -c .)
check_eq "c07-etcd-members.txt" "$(tr -d '[:space:]' < "$CKA_ANS/c07-etcd-members.txt" 2>/dev/null)" "$members"
ep=$(kj -n kube-system cm kubeadm-config '{.data.ClusterConfiguration}' | awk '/controlPlaneEndpoint:/{print $2}')
check_eq "c07-endpoint.txt" "$(tr -d '[:space:]' < "$CKA_ANS/c07-endpoint.txt" 2>/dev/null)" "${ep:-none}"
topo=external; kubectl -n kube-system get pods -l component=etcd --no-headers 2>/dev/null | grep -q . && topo=stacked
check_eq "c07-topology.txt" "$(tr -d '[:space:]' < "$CKA_ANS/c07-topology.txt" 2>/dev/null)" "$topo"
verify_done
