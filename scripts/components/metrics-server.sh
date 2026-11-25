#!/usr/bin/env bash
# Install metrics-server (pinned, multi-arch) unless the metrics API already works.
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
avail() { [ "$(kj apiservice v1beta1.metrics.k8s.io '{.status.conditions[?(@.type=="Available")].status}')" = "True" ]; }
if avail && kubectl top nodes >/dev/null 2>&1; then info "metrics-server already working"; exit 0; fi
v="$METRICS_SERVER_VERSION"; [ "$(server_minor)" -lt 34 ] && v="$METRICS_SERVER_VERSION_OLD"
if ! kubectl -n kube-system get deploy metrics-server >/dev/null 2>&1; then
  info "installing metrics-server $v"
  kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/download/${v}/components.yaml" >/dev/null
fi
# kubeadm kubelets use self-signed serving certs -> metrics-server needs --kubelet-insecure-tls
if ! kj -n kube-system deploy metrics-server '{.spec.template.spec.containers[0].args}' | grep -q kubelet-insecure-tls; then
  kubectl -n kube-system patch deploy metrics-server --type=json \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
fi
wait_deploy kube-system metrics-server 300 || die "metrics-server did not become ready"
info "waiting for first metrics (up to 90s)"
wait_for 90 kubectl top nodes || warn "metrics not available yet; retry 'kubectl top nodes' in a minute"
info "metrics-server ready"
