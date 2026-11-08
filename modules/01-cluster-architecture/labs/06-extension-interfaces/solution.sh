#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node)
kj node "$CP" '{.status.nodeInfo.containerRuntimeVersion}' > "$CKA_ANS/c06-runtime.txt"
kj -n kube-system cm kubeadm-config '{.data.ClusterConfiguration}' | awk '/podSubnet/{print $2}' > "$CKA_ANS/c06-pod-cidr.txt"
kubectl get csidrivers --no-headers 2>/dev/null | grep -c . > "$CKA_ANS/c06-csidrivers.txt" || true
nexec "$CP" - <<'SH'
ep=$(awk '/containerRuntimeEndpoint:/{print $2}' /var/lib/kubelet/config.yaml)
[ -n "$ep" ] || ep=$(grep -o 'container-runtime-endpoint=[^ "]*' /var/lib/kubelet/kubeadm-flags.env | cut -d= -f2)
echo "$ep" > /root/cka-answers/c06-cri-socket.txt
f=$(ls /etc/cni/net.d/ | sort | head -1); echo "$f" > /root/cka-answers/c06-cni.txt
grep -m1 '"type"' "/etc/cni/net.d/$f" | sed 's/.*"type": *"\([^"]*\)".*/\1/' > /root/cka-answers/c06-cni-plugin.txt
SH
