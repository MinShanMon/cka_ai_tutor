#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(cat "$CKA_SESSION/c08-node" 2>/dev/null || second_worker); CP=$(control_plane_node)
check "node $N is registered" kubectl get node "$N"
check_retry "node $N Ready" 60 node_ready "$N"
check_eq "label cka/rejoined=true" "$(kj node "$N" '{.metadata.labels.cka/rejoined}')" "true"
toks=$(nexec "$CP" 'kubeadm token list 2>/dev/null' 2>/dev/null)
check "a token with description cka-lab exists" sh -c "echo '$toks' | grep -q cka-lab"
check "its TTL is at most 2h (1h.. or less)" sh -c "echo '$toks' | grep cka-lab | awk '{print \$2}' | grep -Eq '^(1h[0-9]+m|[0-9]+m|1h|2h|[0-9]+m[0-9]+s)$'"
hash=sha256:$(nexec "$CP" "openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl pkey -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //'" 2>/dev/null | tail -1)
check_eq "c08-ca-hash.txt matches the cluster CA" "$(tr -d '[:space:]' < "$CKA_ANS/c08-ca-hash.txt" 2>/dev/null)" "$hash"
verify_done
