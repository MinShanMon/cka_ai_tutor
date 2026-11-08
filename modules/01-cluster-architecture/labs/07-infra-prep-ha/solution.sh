#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(cat "$CKA_SESSION/c07-node"); CP=$(control_plane_node)
nexec "$W" - <<'SH'
printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/k8s.conf; modprobe overlay; modprobe br_netfilter
printf 'net.bridge.bridge-nf-call-iptables = 1\nnet.bridge.bridge-nf-call-ip6tables = 1\nnet.ipv4.ip_forward = 1\n' > /etc/sysctl.d/k8s.conf
sysctl --system >/dev/null; swapoff -a; sed -i -E '/^[^#].*[[:space:]]swap[[:space:]]/ s/^/#/' /etc/fstab
SH
nexec "$CP" 'etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key member list' | grep -c . > "$CKA_ANS/c07-etcd-members.txt"
ep=$(kj -n kube-system cm kubeadm-config '{.data.ClusterConfiguration}' | awk '/controlPlaneEndpoint:/{print $2}')
echo "${ep:-none}" > "$CKA_ANS/c07-endpoint.txt"
if kubectl -n kube-system get pods -l component=etcd --no-headers 2>/dev/null | grep -q .; then echo stacked; else echo external; fi > "$CKA_ANS/c07-topology.txt"
