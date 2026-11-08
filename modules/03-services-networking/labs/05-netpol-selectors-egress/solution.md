# Solution 03-05

```bash
k label ns n05-mon team=monitoring
```

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: backend-ingress, namespace: n05-app}
spec:
  podSelector: {matchLabels: {app: backend}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {team: monitoring}}
      podSelector: {matchLabels: {role: scraper}}
    ports: [{protocol: TCP, port: 8080}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: backend-egress, namespace: n05-app}
spec:
  podSelector: {matchLabels: {app: backend}}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
      podSelector: {matchLabels: {k8s-app: kube-dns}}
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: n05-data}}
      podSelector: {matchLabels: {app: db}}
    ports: [{protocol: TCP, port: 5432}]
```

```bash
c() { k -n $1 exec $2 -- /agnhost connect $3 --timeout=3s && echo OK || echo BLOCKED; }
c n05-mon scraper backend.n05-app:8080     # OK
c n05-mon grafana backend.n05-app:8080     # BLOCKED (wrong pod label)
c n05-other intruder backend.n05-app:8080  # BLOCKED (wrong namespace)
c n05-app backend db.n05-data:5432         # OK
c n05-app backend web.n05-other:80         # BLOCKED
```
