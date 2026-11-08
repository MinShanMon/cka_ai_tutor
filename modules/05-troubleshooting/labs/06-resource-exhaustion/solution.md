# Solution 05-06

```bash
k -n t06 get deploy                      # batch 3/5, report 0/1
k -n t06 describe rs -l app=batch | grep -i quota
k -n t06 describe rs -l app=report | grep -i 'must specify'
k -n t06 describe quota compute          # Used vs Hard
```

Budget after the fix:

| Workload | requests.cpu |
|---|---|
| batch, 5 × 150m | 750m |
| report, 1 × 100m (LimitRange default) | 100m |
| **Total** | **850m**, under the 1-CPU quota |

```bash
cat <<YAML | k apply -f -
apiVersion: v1
kind: LimitRange
metadata: {name: defaults, namespace: t06}
spec:
  limits:
  - type: Container
    defaultRequest: {cpu: 100m, memory: 64Mi}
    default: {memory: 128Mi}
YAML
k -n t06 rollout restart deploy report
k -n t06 set resources deploy batch --requests=cpu=150m,memory=64Mi
echo requests.cpu > ~/cka-answers/t06-quota.txt
k -n t06 describe quota compute
```

How the two objects work: a LimitRange only changes pods **at admission**. Existing pods stay as they were, which is why the restart is needed. The quota is checked when each pod is created.
