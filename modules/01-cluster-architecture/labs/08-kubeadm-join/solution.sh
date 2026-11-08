#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(cat "$CKA_SESSION/c08-node"); CP=$(control_plane_node)
TOKEN=$(nexec "$CP" 'kubeadm token create --ttl 2h --description cka-lab' | tail -1)
HASH=sha256:$(nexec "$CP" "openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //'" | tail -1)
echo "$HASH" > "$CKA_ANS/c08-ca-hash.txt"
EP=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}' | sed 's#https://##')
nexec "$N" "kubeadm join $EP --token $TOKEN --discovery-token-ca-cert-hash $HASH" >/dev/null 2>&1
wait_for 180 node_ready "$N"
kubectl label node "$N" cka/rejoined=true --overwrite >/dev/null
