#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
N=$(cat "$CKA_SESSION/w06-node")
p=$(nexec "$N" "awk '/staticPodPath:/{print \$2}' /var/lib/kubelet/config.yaml" | tail -1)
echo "$p" > "$CKA_ANS/w06-path.txt"
y=$(kubectl run static-web --image="$IMG_NGINX" --labels=cka-tutor=w06 --port=80 --dry-run=client -o yaml)
nexec "$N" "cat > $p/static-web.yaml <<'Y'
$y
Y"
wait_for 90 kubectl get pod "static-web-$N"
echo "static-web-$N" > "$CKA_ANS/w06-mirror.txt"
kubectl delete pod "static-web-$N" >/dev/null; sleep 5
wait_for 60 kubectl get pod "static-web-$N"
