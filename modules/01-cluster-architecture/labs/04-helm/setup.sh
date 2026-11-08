#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
"$CKA_ROOT/scripts/components/helm.sh" >/dev/null
helm -n c04 uninstall web >/dev/null 2>&1 || true
helm repo remove podinfo >/dev/null 2>&1 || true
reset_ns c04
rm -f "${CKA_ANS:?}"/c04-*
info "helm $(helm version --short) ready; namespace c04 is empty; repo 'podinfo' is NOT added yet"
