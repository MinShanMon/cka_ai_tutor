#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(cat "$CKA_SESSION/c10-node" 2>/dev/null || first_worker)
gone=1; for p in $(cat "$CKA_SESSION/c10-before" 2>/dev/null); do kubectl -n c10 get "$p" >/dev/null 2>&1 && gone=0; done
check "original web/cache pods on $N were evicted" test "$gone" = 1
check "bare pod standalone deleted" sh -c '! kubectl -n c10 get pod standalone'
check_eq "PDB web-pdb unchanged (minAvailable 3)" "$(kj -n c10 pdb web-pdb '{.spec.minAvailable}')" "3"
check_eq "node $N schedulable again" "$(kj node "$N" '{.spec.unschedulable}')" ""
check_retry "web 4/4 ready" 60 deploy_ready c10 web 4
check_retry "cache 1/1 ready (back on $N)" 60 deploy_ready c10 cache 1
verify_done
