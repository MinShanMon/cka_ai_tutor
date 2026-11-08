# Solution 03-02

```bash
k -n n02 create service clusterip db --clusterip=None --tcp=80:80     # selector app=db is generated
k -n n02 exec client -- nslookup db-0.db.n02.svc.cluster.local

k -n n02 get endpointslices -l kubernetes.io/service-name=web \
  -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]} {.conditions.ready}{"\n"}{end}'
#   two "true", one "false" (web-b's readiness probe hits /healthz -> 404)
echo 2 > ~/cka-answers/n02-ready.txt

IP=$(k -n n02 get pod legacy-backend -o jsonpath='{.status.podIP}')
cat <<YAML | k apply -f -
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
k -n n02 exec client -- wget -qO- -T2 http://legacy
```

Key facts:
- Pods that aren't Ready stay in the slice with `ready: false`, and kube-proxy doesn't send traffic to them.
- `kubectl get endpoints` (the legacy Endpoints API) still works but is deprecated. Use EndpointSlices.
