## Hint 1
`kubectl label node <n> zone=east`. Generate the base YAML with `kubectl run ... $do` and `kubectl create deploy ... $do`, then add `nodeSelector` and `affinity`.

## Hint 2
- `affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[].matchExpressions[]`
- `affinity.nodeAffinity.preferredDuringSchedulingIgnoredDuringExecution[] = {weight, preference: {matchExpressions}}`
- `affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[] = {labelSelector, topologyKey}`

## Hint 3
```yaml
affinity:
  podAntiAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
    - labelSelector: {matchLabels: {app: spread}}
      topologyKey: kubernetes.io/hostname
tolerations:
- {key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}
```
