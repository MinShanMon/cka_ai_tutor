## Hint 1
- `kubectl create quota team-quota --hard=requests.cpu=2,...`
- A LimitRange has no `create` command. Write it in YAML; it's short.
- `kubectl set resources` sets requests and limits on a Deployment.

## Hint 2
- A pod is **Guaranteed** when every container has requests equal to limits for both CPU and memory. Setting only limits works too, because the requests default to the limits.
- `kubectl get pod defaults -o yaml | grep -A6 resources` shows what the LimitRange injected.

## Hint 3
```yaml
apiVersion: v1
kind: LimitRange
metadata: {name: container-limits, namespace: w07}
spec:
  limits:
  - type: Container
    default: {cpu: 500m, memory: 256Mi}
    defaultRequest: {cpu: 100m, memory: 128Mi}
    max: {cpu: "1", memory: 1Gi}
```
Used CPU = 2×200m (app) + 100m (defaults) + 100m (guaranteed) = `600m`.
