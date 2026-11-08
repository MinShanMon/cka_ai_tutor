#!/usr/bin/env bash
set -euo pipefail
kubectl -n t04 patch svc web-svc --type=merge -p '{"spec":{"selector":{"app":"web","tier":"frontend"}}}' >/dev/null
kubectl -n t04 patch svc web-svc --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]' >/dev/null
kubectl -n t04 patch svc api-svc --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":"api"}]' >/dev/null
