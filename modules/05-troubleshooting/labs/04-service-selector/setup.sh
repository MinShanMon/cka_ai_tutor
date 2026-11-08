#!/usr/bin/env bash
# Two Services that look fine but don't work: wrong selector + wrong targetPort, wrong named port.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
reset_ns t04
kubectl -n t04 apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 2
  selector: {matchLabels: {app: web, tier: frontend}}
  template:
    metadata: {labels: {app: web, tier: frontend}}
    spec:
      containers:
      - name: nginx
        image: $IMG_NGINX
        ports: [{name: http, containerPort: 80}]
---
apiVersion: v1
kind: Service
metadata: {name: web-svc}
spec:
  selector: {app: webapp, tier: frontend}
  ports: [{port: 80, targetPort: 8080}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: api}
spec:
  replicas: 2
  selector: {matchLabels: {app: api}}
  template:
    metadata: {labels: {app: api}}
    spec:
      containers:
      - name: api
        image: $IMG_AGNHOST
        args: ["netexec", "--http-port=8080"]
        ports: [{name: api, containerPort: 8080}]
---
apiVersion: v1
kind: Service
metadata: {name: api-svc}
spec:
  selector: {app: api}
  ports: [{port: 8080, targetPort: http-api}]
YAML
ensure_client t04
wait_deploy t04 web; wait_deploy t04 api
info "namespace t04 ready (client pod: t04/client)"
