#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n w01 patch deploy web -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}' >/dev/null
kubectl -n w01 set image deploy/web nginx=nginx:1.31-alpine >/dev/null
kubectl -n w01 annotate deploy/web kubernetes.io/change-cause="upgrade to 1.31" --overwrite >/dev/null
wait_deploy w01 web 120
kubectl -n w01 set image deploy/web nginx=nginx:9.99-broken >/dev/null; sleep 10
kubectl -n w01 rollout undo deploy/web >/dev/null
kubectl -n w01 scale deploy web --replicas=5 >/dev/null
wait_deploy w01 web 120
kubectl -n w01 rollout history deploy/web | awk 'NF{r=$1} END{print r}' > "$CKA_ANS/w01-revision.txt"
