# Solution 02-07

```bash
k -n w07 create quota team-quota --hard=requests.cpu=2,requests.memory=2Gi,limits.cpu=4,limits.memory=4Gi,pods=10
cat <<YAML | k apply -f -
apiVersion: v1
kind: LimitRange
metadata: {name: container-limits, namespace: w07}
spec:
  limits:
  - type: Container
    default: {cpu: 500m, memory: 256Mi}
    defaultRequest: {cpu: 100m, memory: 128Mi}
    max: {cpu: "1", memory: 1Gi}
YAML
k -n w07 create deploy app --image=nginx:1.30-alpine --replicas=2
k -n w07 set resources deploy app --requests=cpu=200m,memory=128Mi --limits=cpu=400m,memory=256Mi
k -n w07 run defaults --image=busybox:1.37 -- sleep 3600
k -n w07 run guaranteed --image=busybox:1.37 $do -- sleep 3600 > g.yaml
#   resources: {requests: {cpu: 100m, memory: 64Mi}, limits: {cpu: 100m, memory: 64Mi}}
k apply -f g.yaml
k -n w07 get pod guaranteed -o jsonpath='{.status.qosClass}'      # Guaranteed
k -n w07 run huge --image=busybox:1.37 $do -- sleep 3600 > h.yaml  # add requests cpu: "2" and limits cpu: "2"
k apply -f h.yaml          # Forbidden: maximum cpu usage per Container is 1, but limit is 2   ← LimitRange max
#                            (requests only → "Invalid value ... must be less than or equal to cpu limit of 500m")
echo LimitRange > ~/cka-answers/w07-rejected-by.txt
k -n w07 describe quota team-quota      # requests.cpu  600m  2
echo 600m > ~/cka-answers/w07-used-cpu.txt
```

Order of admission: the **LimitRange** first fills in defaults and checks min/max, then the **ResourceQuota** checks the namespace totals. A pod over the LimitRange max never reaches the quota check.
