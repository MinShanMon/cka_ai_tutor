#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
helm repo add podinfo https://stefanprodan.github.io/podinfo >/dev/null && helm repo update podinfo >/dev/null
helm install web podinfo/podinfo -n c04 --version "$PODINFO_CHART_VERSION" --set replicaCount=2 --set ui.message=hello-cka --wait >/dev/null
helm upgrade web podinfo/podinfo -n c04 --version "$PODINFO_CHART_VERSION_NEW" --reuse-values --set replicaCount=3 --wait >/dev/null
helm rollback web 1 -n c04 --wait >/dev/null
helm history web -n c04 --max 1 | awk 'NR==2{print $1}' > "$CKA_ANS/c04-revision.txt"
helm template web podinfo/podinfo --version "$PODINFO_CHART_VERSION_NEW" --set replicaCount=4 > "$CKA_ANS/c04-manifests.yaml"
