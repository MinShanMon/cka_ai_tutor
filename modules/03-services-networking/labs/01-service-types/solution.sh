#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kj -n n01 pod -l app=web '{.items[0].status.podIP}' > "$CKA_ANS/n01-podip.txt"
kubectl -n n01 expose deploy web --name=web-clusterip --port=80 --target-port=8080 >/dev/null
kubectl -n n01 create service nodeport web-nodeport --tcp=80:8080 --node-port=30180 --dry-run=client -o yaml \
  | sed 's/app: web-nodeport/app: web/' | kubectl -n n01 apply -f - >/dev/null
kubectl -n n01 expose deploy web --name=web-lb --type=LoadBalancer --port=8080 --target-port=8080 >/dev/null
kj -n n01 svc web-lb '{.spec.ports[0].nodePort}' > "$CKA_ANS/n01-lb-nodeport.txt"
kubectl -n n01 create service externalname docs --external-name=kubernetes.io >/dev/null
