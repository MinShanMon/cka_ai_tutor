#!/usr/bin/env bash
# Investigation lab: nothing to break. Clears old answers and makes sure crictl works.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node); [ -n "$CP" ] || die "no control plane node"
"$CKA_ROOT/scripts/components/node-tools.sh" "$CP" >/dev/null
rm -f "${CKA_ANS:?}"/c06-*
nexec "$CP" 'mkdir -p /root/cka-answers; rm -f /root/cka-answers/c06-*'
info "ready. Control plane node: $CP"
