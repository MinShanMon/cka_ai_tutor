## Hint 1
Start from the "Default deny all ingress traffic" example in the docs: `podSelector: {}` with `policyTypes: [Ingress]` and no rules. Then add one allow policy per flow. Policies add up.

## Hint 2
- A `podSelector` inside `from` only matches pods in the policy's **own** namespace. That's why `outsider` stays blocked even though its label is `role=frontend`.
- "Any pod in n04" is `from: [{podSelector: {}}]`.

## Hint 3
```yaml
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
