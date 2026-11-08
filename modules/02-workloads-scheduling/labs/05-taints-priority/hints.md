## Hint 1
- Add a taint: `kubectl taint node <n> key=value:Effect`. Remove it by appending `-`: `kubectl taint node <n> dedicated-`.
- `kubectl create priorityclass -h`

## Hint 2
- A toleration only *allows* scheduling. The nodeSelector is what places the pod on the worker.
- Pods reference the class with `spec.priorityClassName`. Kubernetes then fills in `spec.priority` with the number.

## Hint 3
```yaml
spec:
  nodeSelector: {kubernetes.io/hostname: <worker>}
  tolerations: [{key: dedicated, operator: Equal, value: gpu, effect: NoSchedule}]
```
```bash
k create priorityclass high-priority --value=1000000 --description="business critical"
k create priorityclass low-priority --value=1000
```
