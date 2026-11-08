#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n n02 create service clusterip db --clusterip=None --tcp=80:80 >/dev/null
wait_for 30 sh -c "[ \$(kubectl -n n02 get endpointslices -l kubernetes.io/service-name=web -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{\"\\n\"}{end}' | grep -c .) -ge 3 ]"
kubectl -n n02 get endpointslices -l kubernetes.io/service-name=web -o jsonpath='{range .items[*].endpoints[*]}{.conditions.ready}{"\n"}{end}' | grep -c true > "$CKA_ANS/n02-ready.txt"
IP=$(kj -n n02 pod legacy-backend '{.status.podIP}')
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Service
metadata: {name: legacy, namespace: n02}
spec: {ports: [{port: 80, targetPort: 80}]}
---
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata: {name: legacy-1, namespace: n02, labels: {kubernetes.io/service-name: legacy}}
addressType: IPv4
ports: [{port: 80, protocol: TCP}]
endpoints: [{addresses: ["$IP"]}]
YAML
