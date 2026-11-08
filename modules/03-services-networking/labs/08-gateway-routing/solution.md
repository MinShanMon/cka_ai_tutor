# Solution 03-08

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: split, namespace: n08}
spec:
  parentRefs: [{name: gw}]
  hostnames: [split.cka.test]
  rules:
  - backendRefs:
    - {name: app-v1, port: 80, weight: 80}
    - {name: app-v2, port: 80, weight: 20}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: canary, namespace: n08}
spec:
  parentRefs: [{name: gw}]
  hostnames: [canary.cka.test]
  rules:
  - matches: [{headers: [{name: X-Canary, value: "true"}]}]
    backendRefs: [{name: app-v2, port: 80}]
  - backendRefs: [{name: app-v1, port: 80}]
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: legacy, namespace: n08}
spec:
  parentRefs: [{name: gw}]
  hostnames: [legacy.cka.test]
  rules:
  - matches: [{path: {type: PathPrefix, value: /api}}]
    backendRefs: [{name: app-v1, port: 80}]
  - matches: [{path: {type: PathPrefix, value: /}}]
    backendRefs: [{name: app-v2, port: 80}]
```

```bash
k apply -f routes.yaml
k -n n08 delete ingress legacy
for i in $(seq 10); do k -n n08 exec client -- wget -qO- --header 'Host: split.cka.test' http://traefik.traefik.svc.cluster.local/ | grep Hostname; done
```

How Ingress concepts map to Gateway API:

| Ingress | Gateway API |
|---|---|
| `ingressClassName` | `gatewayClassName` on the Gateway |
| `rules[].host` | `hostnames` |
| `paths[]` | `rules[].matches[].path` |
| `backend.service` | `backendRefs` |
| `tls` | the Gateway listener's `tls.certificateRefs` |

Weights and header matches are standard in Gateway API. With Ingress they need controller-specific annotations.
