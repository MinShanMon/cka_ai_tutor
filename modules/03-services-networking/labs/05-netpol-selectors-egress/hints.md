## Hint 1
`kubectl label ns n05-mon team=monitoring`. Every namespace also has the label `kubernetes.io/metadata.name=<name>`, which is useful for kube-system and `n05-data`.

## Hint 2
- **AND:** put `namespaceSelector` and `podSelector` in the **same** `from` list item. Written as two items they're OR, and `intruder` (role=scraper in n05-other) would get in.
- **Egress:** after `policyTypes: [Egress]` everything not listed is blocked, so DNS needs its own `to` entry.

## Hint 3
```yaml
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
