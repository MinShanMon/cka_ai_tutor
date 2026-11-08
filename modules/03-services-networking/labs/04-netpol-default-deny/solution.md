# Solution 03-04

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-ingress, namespace: n04}
spec: {podSelector: {}, policyTypes: [Ingress]}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-frontend-web, namespace: n04}
spec:
  podSelector: {matchLabels: {app: web}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {role: frontend}}}]
    ports: [{protocol: TCP, port: 80}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-api-internal, namespace: n04}
spec:
  podSelector: {matchLabels: {app: api}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {}}]
    ports: [{protocol: TCP, port: 8080}]
```

```bash
k apply -f np.yaml
k -n n04 exec frontend -- wget -qO- -T2 http://web | head -1   # ok
k -n n04 exec other    -- wget -qO- -T2 http://web             # timeout
k -n n04-ext exec outsider -- wget -qO- -T2 http://api.n04:8080/hostname   # timeout
```

Remember: an empty `podSelector: {}` at **spec** level means "all pods in this namespace". The same empty selector inside **from** means "all pods in this namespace" as sources.
