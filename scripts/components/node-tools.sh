#!/usr/bin/env bash
# Ensure etcdctl + etcdutl (matching the cluster's etcd) and crictl (+config) on a node.
#   ./scripts/components/node-tools.sh [node]   (default: control plane)
# Architecture is detected ON THE NODE with uname -m.
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
node="${1:-$(control_plane_node)}"
etcd_tag=$(kj -n kube-system pods -l component=etcd '{.items[0].spec.containers[0].image}' | sed 's/.*://; s/-.*//')
etcd_v="v${etcd_tag:-${ETCD_FALLBACK_VERSION#v}}"
info "ensuring etcdctl/etcdutl $etcd_v and crictl on $node"
nexec "$node" - <<SH
set -e
case "\$(uname -m)" in x86_64) A=amd64;; aarch64|arm64) A=arm64;; esac
if ! command -v etcdctl >/dev/null || ! command -v etcdutl >/dev/null; then
  cd /tmp && curl -fsSL "https://github.com/etcd-io/etcd/releases/download/${etcd_v}/etcd-${etcd_v}-linux-\$A.tar.gz" | tar -xz
  install -m 0755 etcd-${etcd_v}-linux-\$A/etcdctl etcd-${etcd_v}-linux-\$A/etcdutl /usr/local/bin/
  rm -rf etcd-${etcd_v}-linux-\$A
fi
if ! command -v crictl >/dev/null; then
  curl -fsSL "https://github.com/kubernetes-sigs/cri-tools/releases/download/${CRICTL_VERSION}/crictl-${CRICTL_VERSION}-linux-\$A.tar.gz" | tar -xz -C /usr/local/bin
fi
[ -f /etc/crictl.yaml ] || printf 'runtime-endpoint: unix:///run/containerd/containerd.sock\nimage-endpoint: unix:///run/containerd/containerd.sock\ntimeout: 10\n' > /etc/crictl.yaml
echo "etcdctl: \$(etcdctl version | head -1)"; echo "crictl: \$(crictl --version)"
SH
