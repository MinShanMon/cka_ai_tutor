#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n w03 patch deploy web --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/readinessProbe","value":{"httpGet":{"path":"/","port":80},"periodSeconds":5}},{"op":"add","path":"/spec/template/spec/containers/0/livenessProbe","value":{"tcpSocket":{"port":80},"periodSeconds":10}}]' >/dev/null
kubectl -n w03 patch deploy slow --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/startupProbe","value":{"tcpSocket":{"port":8080},"periodSeconds":2,"failureThreshold":30}}]' >/dev/null
kubectl -n w03 run once --image="$IMG_BUSYBOX" --restart=OnFailure -- sh -c 'exit 1' >/dev/null
wait_deploy w03 web 120; wait_deploy w03 slow 150
