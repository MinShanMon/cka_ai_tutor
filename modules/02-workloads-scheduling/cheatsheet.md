# Workloads & Scheduling cheatsheet

```bash
k create deploy web --image=nginx:1.30-alpine --replicas=3 $do > d.yaml
k set image deploy/web nginx=nginx:1.31-alpine
k annotate deploy/web kubernetes.io/change-cause="upgrade to 1.31" --overwrite
k rollout status|history|undo|pause|resume|restart deploy/web [--to-revision=2]
k scale deploy web --replicas=5
k set resources deploy web --requests=cpu=100m,memory=64Mi --limits=memory=128Mi
k set env deploy/web --from=configmap/app-config ; k set env deploy/web KEY=val

k create cm app-config --from-literal=A=1 --from-file=settings.ini
k create secret generic db --from-literal=user=admin --from-literal=password='S3cr3t!'
k get secret db -o jsonpath='{.data.password}' | base64 --decode

k autoscale deploy web --min=1 --max=5 --cpu=50%      # older kubectl: --cpu-percent=50
k create job pi --image=busybox:1.37 -- sh -c 'echo $((6*7))'
k create cronjob rep --image=busybox:1.37 --schedule='*/5 * * * *' -- date
k create job rep-now --from=cronjob/rep
k create priorityclass high --value=1000000 --description="critical apps"

k taint node N dedicated=gpu:NoSchedule ; k taint node N dedicated-      # remove
k label node N zone=east ; k label node N zone-
k get pods -o wide --sort-by=.spec.nodeName
k patch pod P --subresource resize -p '{"spec":{"containers":[{"name":"c","resources":{"requests":{"cpu":"200m"}}}]}}'
```

## YAML fragments
```yaml
affinity:
  nodeAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      nodeSelectorTerms: [{matchExpressions: [{key: zone, operator: In, values: [east]}]}]
    preferredDuringSchedulingIgnoredDuringExecution:
    - weight: 80
      preference: {matchExpressions: [{key: zone, operator: In, values: [west]}]}
  podAntiAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
    - labelSelector: {matchLabels: {app: spread}}
      topologyKey: kubernetes.io/hostname
tolerations:
- {key: dedicated, operator: Equal, value: gpu, effect: NoSchedule}
- {key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}
startupProbe: {tcpSocket: {port: 8080}, failureThreshold: 30, periodSeconds: 2}
livenessProbe: {httpGet: {path: /, port: 8080}, periodSeconds: 5}
readinessProbe: {httpGet: {path: /, port: 8080}, periodSeconds: 3}
```
