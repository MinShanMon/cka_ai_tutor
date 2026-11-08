# Solution 02-08

```bash
k -n w08 autoscale deploy burner --min=1 --max=4 --cpu-percent=50
k -n w08 set resources deploy web --requests=cpu=100m
k apply -f web-hpa.yaml            # YAML from Hint 3
k -n w08 get hpa -w                # burner: 190%/50% -> REPLICAS 2..4
k -n w08 patch pod resizable --subresource resize \
  -p '{"spec":{"containers":[{"name":"app","resources":{"requests":{"cpu":"150m"}}}]}}'
k -n w08 get pod resizable -o jsonpath='{.status.containerStatuses[0].resources}{"\n"}{.status.containerStatuses[0].restartCount}'
```

How the HPA computes replicas: `desired = ceil(current × currentUtil / targetUtil)`, with utilisation measured against the **request**.
- Scale-up happens fast.
- Scale-down waits for the stabilization window, 300s by default. That stops flapping.
- In-place resize changes the running container's cgroup. For CPU there's no restart; `resizePolicy` controls that per resource.
