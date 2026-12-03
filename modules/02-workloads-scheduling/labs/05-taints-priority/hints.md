## Hint 1
- Add a taint: `kubectl taint node <n> key=value:Effect`. Remove it by appending `-`: `kubectl taint node <n> dedicated-`.
- `kubectl create priorityclass -h`
- Q5: `k -n w05 get pods -o wide -w` in a second terminal shows pods disappearing live.

## Hint 2
- A toleration only *allows* scheduling. The nodeSelector is what places the pod on the worker.
- Pods reference the class with `spec.priorityClassName`. Kubernetes then fills in `spec.priority` with the number.
- A toleration only covers the **effect** it names. `gpu-job`'s NoSchedule toleration does not protect it from a NoExecute taint.
- You can **add** tolerations to a running pod (`k edit pod`), but you can't change or remove existing ones.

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
Q5.3, appended to gpu-job's `tolerations:` list:
```yaml
  - {key: dedicated, operator: Equal, value: gpu, effect: NoExecute}
```
