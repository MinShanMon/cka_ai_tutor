## Hint 1
No Pending pods means the pods were never *created*. Pod creation is the ReplicaSet's job, so read its events:
```bash
k -n t06 get rs
k -n t06 describe rs -l app=batch | tail -5
k -n t06 describe quota compute
```

## Hint 2
- `batch`: "exceeded quota: compute, requested: requests.cpu=300m, used: requests.cpu=900m, limited: requests.cpu=1". Three pods already use 900m.
- `report`: "must specify limits.memory, requests.cpu, requests.memory". Once a quota covers a resource, every pod has to declare it. A LimitRange can fill in defaults.

## Hint 3
```yaml
apiVersion: v1
kind: LimitRange
metadata: {name: defaults, namespace: t06}
spec:
  limits:
  - type: Container
    defaultRequest: {cpu: 100m, memory: 64Mi}
    default: {memory: 128Mi}
```
```bash
k -n t06 rollout restart deploy report   # makes the ReplicaSet retry now
k -n t06 set resources deploy batch --requests=cpu=150m,memory=64Mi
echo requests.cpu > ~/cka-answers/t06-quota.txt
```
