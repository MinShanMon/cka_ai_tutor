#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
kubectl -n t02 patch deploy web --type=json -p='[{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":80}]' >/dev/null
kubectl -n t02 create cm reader-config --from-literal=app.conf="$(printf 'mode=production\nworkers=4')" --dry-run=client -o yaml | kubectl -n t02 apply -f - >/dev/null
kubectl -n t02 rollout restart deploy reader >/dev/null
kubectl -n t02 set resources deploy cache --limits=memory=128Mi >/dev/null
echo OOMKilled > "$CKA_ANS/t02-cache-reason.txt"
for d in web reader cache; do wait_deploy t02 $d 120; done
