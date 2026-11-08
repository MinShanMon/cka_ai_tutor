#!/usr/bin/env bash
# Install Rancher local-path-provisioner (dynamic hostPath PVs) unless already present.
# Marks it default only if the cluster has no default StorageClass.
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
if ! kubectl get sc local-path >/dev/null 2>&1; then
  info "installing local-path-provisioner $LOCAL_PATH_VERSION"
  kubectl apply -f "https://raw.githubusercontent.com/rancher/local-path-provisioner/${LOCAL_PATH_VERSION}/deploy/local-path-storage.yaml" >/dev/null
fi
wait_deploy local-path-storage local-path-provisioner 150 || die "local-path-provisioner not ready"
if ! kubectl get sc -o jsonpath='{range .items[*]}{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | grep -q true; then
  kubectl patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}' >/dev/null
  info "local-path set as default StorageClass"
fi
info "local-path-provisioner ready"
