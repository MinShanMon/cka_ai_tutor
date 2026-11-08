# Solution 02-04

```bash
A=$(sed -n 1p ~/.cka-tutor/session/w04-nodes); B=$(sed -n 2p ~/.cka-tutor/session/w04-nodes)
k label node $A zone=east ; k label node $B disk=ssd
```
```yaml
apiVersion: v1
kind: Pod
metadata: {name: east-only, namespace: w04}
spec:
  nodeSelector: {zone: east}
  containers: [{name: nginx, image: nginx:1.30-alpine}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: fast, namespace: w04}
spec:
  replicas: 2
  selector: {matchLabels: {app: fast}}
  template:
    metadata: {labels: {app: fast}}
    spec:
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms: [{matchExpressions: [{key: disk, operator: In, values: [ssd, nvme]}]}]
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 50
            preference: {matchExpressions: [{key: zone, operator: In, values: [east]}]}
      containers: [{name: nginx, image: nginx:1.30-alpine}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: spread, namespace: w04}
spec:
  replicas: 2
  selector: {matchLabels: {app: spread}}
  template:
    metadata: {labels: {app: spread}}
    spec:
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
          - labelSelector: {matchLabels: {app: spread}}
            topologyKey: kubernetes.io/hostname
      containers: [{name: nginx, image: nginx:1.30-alpine}]
```
```bash
k -n w04 get pods -o wide
```

`IgnoredDuringExecution`: if you change node labels later, running pods stay put. The rules only apply when a pod is scheduled.
