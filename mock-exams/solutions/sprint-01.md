# Solutions: sprint-01

Don't open this until you've run `score-mock.sh`.

## Task 1 (rbacsa)

```bash
k -n s1-1 create sa deployer
k -n s1-1 create role deployer-role --verb=get,list,create,update --resource=deployments
k -n s1-1 create rolebinding deployer-rb --role=deployer-role --serviceaccount=s1-1:deployer
k auth can-i delete deployments -n s1-1 --as=system:serviceaccount:s1-1:deployer > ~/cka-answers/s1-1.txt
```

## Task 2 (rollback)

```bash
k -n s1-2 scale deploy web --replicas=4
k -n s1-2 set image deploy/web nginx=nginx:1.31-alpine && k -n s1-2 rollout status deploy/web
k -n s1-2 rollout undo deploy/web
```

## Task 3 (svc)

```bash
k -n s1-3 expose deploy web --name=web-svc --port=80
k -n s1-3 expose deploy web --name=web-np --type=NodePort --port=80
k -n s1-3 patch svc web-np --type=json -p='[{"op":"replace","path":"/spec/ports/0/nodePort","value":30391}]'
```

## Task 4 (netpolallow)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: db-allow, namespace: s1-4}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress: [{from: [{podSelector: {matchLabels: {role: api}}}], ports: [{protocol: TCP, port: 5432}]}]
```

## Task 5 (pvpvc)

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: {name: s1-5-pv}
spec: {capacity: {storage: 1Gi}, accessModes: [ReadWriteOnce], persistentVolumeReclaimPolicy: Retain, storageClassName: manual, hostPath: {path: /mnt/s1-5}}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: s1-5-pvc, namespace: s1-5}
spec: {storageClassName: manual, accessModes: [ReadWriteOnce], resources: {requests: {storage: 500Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: storage-pod, namespace: s1-5}
spec:
  containers: [{name: web, image: nginx:1.30-alpine, volumeMounts: [{name: d, mountPath: /usr/share/nginx/html}]}]
  volumes: [{name: d, persistentVolumeClaim: {claimName: s1-5-pvc}}]
```

## Task 6 (crashcmd)

`kubectl -n s1-6 logs deploy/shop` reports that `/etc/nginx/shop.conf` doesn't exist. Remove the `command` (the image's default command works), or point `-c` at `/etc/nginx/nginx.conf`:
```bash
k -n s1-6 patch deploy shop --type=json -p='[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]'
```

## Task 7 (dnspolicy)

A pod's `dnsPolicy` can't be changed while it runs. Export it, set `dnsPolicy: ClusterFirst`, remove `dnsConfig`, and re-create it:
```bash
k -n s1-7 get pod dnsapp -o yaml > p.yaml   # edit
k -n s1-7 replace --force -f p.yaml
echo api.s1-7.svc.cluster.local > ~/cka-answers/s1-7.txt
```

## Task 8 (hpa)

```bash
k -n s1-8 set resources deploy web --requests=cpu=100m
k -n s1-8 autoscale deploy web --min=2 --max=5 --cpu-percent=70    # creates autoscaling/v2
```

## Task 9 (kubeletstopped)

```bash
ssh <worker>; sudo -i; systemctl status kubelet; systemctl enable --now kubelet
```

