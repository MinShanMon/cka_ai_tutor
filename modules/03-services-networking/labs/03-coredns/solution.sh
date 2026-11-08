#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
cf=$(kj -n kube-system cm coredns '{.data.Corefile}')
new=$(printf '%s\n' "$cf" | awk '{print} /^[[:space:]]*ready[[:space:]]*$/ && !done {print "    hosts {\n       10.10.10.10 registry.cka.local\n       fallthrough\n    }\n    rewrite name api.internal web.n03.svc.cluster.local"; done=1}')
kubectl -n kube-system create cm coredns --from-literal=Corefile="$new" --dry-run=client -o yaml | kubectl -n kube-system apply -f - >/dev/null 2>&1
kubectl -n kube-system rollout restart deploy coredns >/dev/null; wait_deploy kube-system coredns 120
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: dns-tuned, namespace: n03}
spec:
  dnsConfig: {options: [{name: ndots, value: "2"}]}
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"]}]
YAML
echo web.n03.svc.cluster.local > "$CKA_ANS/n03-svc-fqdn.txt"
echo "$(kj -n n03 pod client '{.status.podIP}' | tr . -).n03.pod.cluster.local" > "$CKA_ANS/n03-pod-a.txt"
kubectl -n n03 wait --for=condition=Ready pod/dns-tuned --timeout=60s >/dev/null
