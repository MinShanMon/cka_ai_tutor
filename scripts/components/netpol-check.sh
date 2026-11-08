#!/usr/bin/env bash
# Does this cluster's CNI enforce NetworkPolicy? (Calico/Cilium: yes. Plain flannel: no.)
# Result cached per session in $CKA_SESSION/netpol. Prints a warning if not enforced.
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/lib.sh"
if [ -s "$CKA_SESSION/netpol" ]; then r=$(cat "$CKA_SESSION/netpol")
else
  ns=cka-netpol-check; reset_ns $ns
  kubectl -n $ns run srv --image="$IMG_AGNHOST" --labels=app=srv --port=8080 -- netexec --http-port=8080 >/dev/null
  kubectl -n $ns expose pod srv --port=8080 >/dev/null
  ensure_client $ns
  kubectl -n $ns wait --for=condition=Ready pod/srv --timeout=90s >/dev/null
  r=unknown
  if wait_for 20 http_ok $ns client http://srv:8080/hostname; then
    kubectl -n $ns apply -f - >/dev/null <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: deny}
spec: {podSelector: {}, policyTypes: [Ingress]}
YAML
    if wait_for 15 sh -c "! kubectl -n $ns exec client -- wget -q -O /dev/null -T 2 http://srv:8080/hostname"; then r=yes; else r=no; fi
  fi
  kubectl delete ns $ns --wait=false >/dev/null
  echo "$r" > "$CKA_SESSION/netpol"
fi
case "$r" in
  yes) info "CNI enforces NetworkPolicy" ;;
  *) warn "this cluster's CNI does NOT seem to enforce NetworkPolicy (result: $r). NetworkPolicy labs can be written but verify will fail on traffic checks." ;;
esac
