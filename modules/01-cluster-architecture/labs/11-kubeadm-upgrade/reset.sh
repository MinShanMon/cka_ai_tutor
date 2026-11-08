#!/usr/bin/env bash
# An upgrade cannot be rolled back with kubeadm. Locally: restore the VM snapshot.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
if [ "$(cka_env)" = local-mac ]; then exec "$CKA_ROOT/local-lab/restore.sh"
elif is_local; then die "run local-lab/restore.sh from the Mac"
else
  warn "sandbox: an upgrade cannot be undone. Finish it (kubeadm upgrade apply/node + kubelet) or start a new sandbox."
  for n in $(kubectl get nodes -o name); do kubectl uncordon "${n#node/}" >/dev/null 2>&1 || true; done
fi
