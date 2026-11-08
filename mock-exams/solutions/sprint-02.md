# Solutions: sprint-02

Don't open this until you've run `score-mock.sh`.

## Task 1 (cmenv)

```bash
k -n s2-1 create cm app-cfg --from-literal=LEVEL=debug
k -n s2-1 create secret generic app-sec --from-literal=DB_PASS=Pa55w0rd
k -n s2-1 run cfg-pod --image=busybox:1.37 $do -- sleep 3600 > p.yaml
#  env: [{name: LOG_LEVEL, valueFrom: {configMapKeyRef: {name: app-cfg, key: LEVEL}}}]
#  envFrom: [{secretRef: {name: app-sec}}]
#  volumeMounts: [{name: c, mountPath: /config}]   volumes: [{name: c, configMap: {name: app-cfg}}]
k apply -f p.yaml
```

## Task 2 (saclusterrole)

```bash
k -n s2-2 create sa monitor
k create clusterrole s2-2-node-viewer --verb=get,list,watch --resource=nodes
k create clusterrolebinding s2-2-node-viewer --clusterrole=s2-2-node-viewer --serviceaccount=s2-2:monitor
k -n s2-2 set serviceaccount deploy agent monitor
```

## Task 3 (ingress)

```bash
k -n s2-3 create ingress store-ing --class=traefik --rule="shop.s2.test/*=store:80"
```

## Task 4 (gateway)

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: gw, namespace: s2-4}
spec: {gatewayClassName: traefik, listeners: [{name: http, protocol: HTTP, port: 8000}]}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: app-route, namespace: s2-4}
spec: {parentRefs: [{name: gw}], hostnames: [app.s2.test], rules: [{backendRefs: [{name: app, port: 80}]}]}
```

## Task 5 (scdyn)

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: s2-fast}
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Delete
```
Then create PVC `data` with `storageClassName: s2-fast`, and a pod that mounts it.

## Task 6 (pullOOM)

```bash
k -n s2-6 set image deploy/worker init=busybox:1.37
k -n s2-6 set resources deploy worker -c main --limits=memory=128Mi
```

## Task 7 (quota)

```bash
k -n s2-7 describe rs -l app=report | tail -3     # must specify requests/limits
k -n s2-7 set resources deploy report --requests=cpu=100m,memory=64Mi --limits=memory=128Mi
k -n s2-7 set resources deploy batch --requests=cpu=150m,memory=32Mi    # 4x150m + 100m = 700m <= 800m
```

## Task 8 (static)

```bash
k run s2-static --image=nginx:1.30-alpine $do > s2-static.yaml
ssh <worker>; sudo -i; grep staticPodPath /var/lib/kubelet/config.yaml
cat > /etc/kubernetes/manifests/s2-static.yaml    # paste
```

## Task 9 (etcdsnap)

```bash
ssh <cp>; sudo -i
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /root/s2-etcd.db
etcdutl snapshot status /root/s2-etcd.db -w table
```

