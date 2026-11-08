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
k taint node $W dedicated-
k -n w05 get pod gpu-job -o wide          # still Running
echo NoExecute > ~/cka-answers/w05-effect.txt
k -n w05 get pods -o custom-columns=NAME:.metadata.name,PRIO:.spec.priority
```

When the cluster runs out of room, the scheduler can **preempt** (evict) lower-priority pods to fit a pending higher-priority one. `preemptionPolicy: Never` turns that off for a class.
