#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns w01
kubectl -n w01 create deploy web --image="$IMG_NGINX" --replicas=4 >/dev/null
wait_deploy w01 web
info "deployment w01/web running $IMG_NGINX"
