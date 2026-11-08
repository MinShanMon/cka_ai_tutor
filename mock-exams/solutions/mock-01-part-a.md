# Solutions: mock-01/part-a

Don't open this until you've run `score-mock.sh`.

## Task 1 (rollback)

```bash
k -n m1a-1 scale deploy api --replicas=4
k -n m1a-1 set image deploy/api nginx=nginx:1.31-alpine && k -n m1a-1 rollout status deploy/api
k -n m1a-1 rollout undo deploy/api
```

## Task 2 (rbacsa)

```bash
k -n m1a-2 create sa deployer
k -n m1a-2 create role deployer-role --verb=get,list,create,update --resource=deployments
k -n m1a-2 create rolebinding deployer-rb --role=deployer-role --serviceaccount=m1a-2:deployer
k auth can-i delete deployments -n m1a-2 --as=system:serviceaccount:m1a-2:deployer > ~/cka-answers/m1a-2.txt
```

## Task 3 (crashcmd)

`kubectl -n m1a-3 logs deploy/shop` reports that `/etc/nginx/shop.conf` doesn't exist. Remove the `command` (the image's default command works), or point `-c` at `/etc/nginx/nginx.conf`:
```bash
k -n m1a-3 patch deploy shop --type=json -p='[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]'
```

## Task 4 (svc)

```bash
k -n m1a-4 expose deploy web --name=web-svc --port=80
k -n m1a-4 expose deploy web --name=web-np --type=NodePort --port=80
k -n m1a-4 patch svc web-np --type=json -p='[{"op":"replace","path":"/spec/ports/0/nodePort","value":30281}]'
```

## Task 5 (netpolallow)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: db-allow, namespace: m1a-5}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress: [{from: [{podSelector: {matchLabels: {role: api}}}], ports: [{protocol: TCP, port: 5432}]}]
```

## Task 6 (pvpvc)

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: {name: m1a-6-pv}
spec: {capacity: {storage: 1Gi}, accessModes: [ReadWriteOnce], persistentVolumeReclaimPolicy: Retain, storageClassName: slow, hostPath: {path: /mnt/m1a-6}}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: m1a-6-pvc, namespace: m1a-6}
spec: {storageClassName: slow, accessModes: [ReadWriteOnce], resources: {requests: {storage: 500Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: storage-pod, namespace: m1a-6}
spec:
  containers: [{name: web, image: nginx:1.30-alpine, volumeMounts: [{name: d, mountPath: /usr/share/nginx/html}]}]
  volumes: [{name: d, persistentVolumeClaim: {claimName: m1a-6-pvc}}]
```

## Task 7 (svcsel)

There are two bugs: the selector `app: check-out` should be `app: checkout`, and `targetPort` should be 9090, the port the container listens on.
```bash
k -n m1a-7 patch svc checkout --type=merge -p '{"spec":{"selector":{"app":"checkout"}}}'
k -n m1a-7 patch svc checkout --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":9090}]'
```

## Task 8 (helminstall)

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo && helm repo update
helm install metrics podinfo/podinfo -n m1a-8 --version 6.16.0 --set replicaCount=2
```

## Task 9 (nodeselector)

```bash
k label node <first-worker> m1a=gold
k -n m1a-9 run pinned --image=nginx:1.30-alpine $do > p.yaml    # add spec.nodeSelector: {m1a: gold}
k apply -f p.yaml
```

## Task 10 (topcpu)

```bash
k top pods -n m1a-10 --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > ~/cka-answers/m1a-10.txt
```

