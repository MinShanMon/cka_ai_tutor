#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns s02
kubectl delete sc fast --ignore-not-found >/dev/null
"$CKA_ROOT/scripts/components/local-path.sh" >/dev/null
rm -f "${CKA_ANS:?}"/s02-*
info "namespace s02 ready; current StorageClasses:"; kubectl get sc
