## Hint 1
- `kubectl autoscale deploy burner --min=1 --max=4 --cpu-percent=50`. Newer kubectl versions call the flag `--cpu=50%`; check `kubectl autoscale -h`.
- `kubectl get hpa -w` shows TARGETS and REPLICAS. `<unknown>` means there are no metrics yet, or the pods have no CPU request.

## Hint 2
- The HPA v2 fields are `spec.metrics[].resource.target.averageUtilization` and `spec.behavior.scaleDown.stabilizationWindowSeconds`.
- In-place resize goes through the pod's `resize` subresource: `kubectl patch pod ... --subresource resize`.

## Hint 3
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: web, namespace: w08}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: web}
  minReplicas: 2
  maxReplicas: 6
  metrics:
  - type: Resource
    resource: {name: cpu, target: {type: Utilization, averageUtilization: 70}}
  behavior:
    scaleDown: {stabilizationWindowSeconds: 30}
```
```bash
k -n w08 set resources deploy web --requests=cpu=100m
k -n w08 patch pod resizable --subresource resize -p '{"spec":{"containers":[{"name":"app","resources":{"requests":{"cpu":"150m"}}}]}}'
```
