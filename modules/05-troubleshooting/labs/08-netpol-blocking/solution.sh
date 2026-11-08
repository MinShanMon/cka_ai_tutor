#!/usr/bin/env bash
set -euo pipefail
kubectl -n t08 patch netpol allow-dns --type=json -p='[{"op":"replace","path":"/spec/egress/0/to/0/namespaceSelector/matchLabels","value":{"kubernetes.io/metadata.name":"kube-system"}}]' >/dev/null
kubectl -n t08 patch netpol backend-ingress --type=json -p='[{"op":"replace","path":"/spec/ingress/0/from/0/podSelector/matchLabels","value":{"app":"frontend"}}]' >/dev/null
kubectl -n t08 patch netpol db-ingress --type=json -p='[{"op":"replace","path":"/spec/ingress/0/ports/0/port","value":6379}]' >/dev/null
