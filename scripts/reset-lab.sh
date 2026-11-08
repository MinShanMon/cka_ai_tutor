#!/usr/bin/env bash
# Repair the cluster after a destructive lab.
#   reset-lab.sh <module> <lab>              run the lab's reset.sh
#   reset-lab.sh <module> <lab> --snapshot   (local) restore the clean VM snapshot instead
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/lib.sh"
[ $# -ge 2 ] || die "usage: reset-lab.sh <module> <lab> [--snapshot]"
LAB=$(resolve_lab "$1" "$2")
if [ "${3:-}" = "--snapshot" ]; then
  is_local || die "--snapshot only works in the local lab"
  [ "$(cka_env)" = local-mac ] || die "run snapshot restore from the Mac: local-lab/restore.sh"
  exec "$CKA_ROOT/local-lab/restore.sh"
fi
if [ -x "$CKA_ROOT/$LAB/reset.sh" ]; then "$CKA_ROOT/$LAB/reset.sh"
else
  info "no reset.sh: deleting the lab namespace(s) instead"
  for ns in $(kubectl get ns -l cka-tutor=lab -o name 2>/dev/null); do kubectl delete "$ns" --wait=false; done
fi
