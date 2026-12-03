# Solution 02-05

```bash
W=$(cat ~/.cka-tutor/session/w05-node)
k taint node $W dedicated=gpu:NoSchedule
cat <<YAML | k apply -f -
apiVersion: v1
kind: Pod
metadata: {name: gpu-job, namespace: w05}
spec:
  nodeSelector: {kubernetes.io/hostname: $W}
  tolerations: [{key: dedicated, operator: Equal, value: gpu, effect: NoSchedule}]
  containers: [{name: c, image: busybox:1.37, command: [sleep, "3600"]}]
YAML
k create priorityclass high-priority --value=1000000 --description="business critical"
k create priorityclass low-priority --value=1000
k -n w05 create deploy critical --image=nginx:1.30-alpine --replicas=2 $do > c.yaml
#   add under template.spec:
#     priorityClassName: high-priority
#     tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
k apply -f c.yaml
```

Q5:
```bash
k taint node $W dedicated-                                   # 5.1
k -n w05 run visitor --image=busybox:1.37 $do -- sleep 3600 > visitor.yaml
#   add under spec:  nodeSelector: {kubernetes.io/hostname: <W>}
k apply -f visitor.yaml                                      # 5.2
k -n w05 edit pod gpu-job                                    # 5.3: append to tolerations:
#   - {key: dedicated, operator: Equal, value: gpu, effect: NoExecute}
k -n w05 get pods -o wide -w &                               # watch (or in a 2nd terminal)
k taint node $W dedicated=gpu:NoExecute                      # 5.4: visitor disappears, gpu-job stays
echo visitor > ~/cka-answers/w05-evicted.txt
k taint node $W dedicated-                                   # 5.5
k -n w05 get pods -o custom-columns=NAME:.metadata.name,PRIO:.spec.priority
```

Why only `visitor` is evicted:

| Pod | Tolerations for `dedicated` | NoExecute taint added |
|---|---|---|
| `visitor` | none | evicted at once |
| `gpu-job` | `gpu:NoSchedule` **and** `gpu:NoExecute` | stays |
| `gpu-job` without step 5.3 | only `gpu:NoSchedule` | **evicted too**: a toleration only covers the effect it names |

Notes:
- `NoSchedule` only blocks new pods. `NoExecute` also evicts running pods that don't tolerate it.
- A running pod's `spec.tolerations` may only be **added to** (not changed or removed). That's why `k edit pod` works for 5.3, while most other pod spec changes (env, volumes, command) are forbidden.
- Leaving `effect` out of a toleration covers every effect of that key: `{key: dedicated, operator: Equal, value: gpu}` would have tolerated both taints at once.
- When the cluster runs out of room, the scheduler can **preempt** (evict) lower-priority pods to fit a pending higher-priority one. `preemptionPolicy: Never` turns that off for a class.
