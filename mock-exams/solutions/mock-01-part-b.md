# Solutions: mock-01/part-b

Don't open this until you've run `score-mock.sh`.

## Task 1 (cmenv)

```bash
k -n m1b-1 create cm app-cfg --from-literal=LEVEL=debug
k -n m1b-1 create secret generic app-sec --from-literal=DB_PASS=Pa55w0rd
k -n m1b-1 run cfg-pod --image=busybox:1.37 $do -- sleep 3600 > p.yaml
#  env: [{name: LOG_LEVEL, valueFrom: {configMapKeyRef: {name: app-cfg, key: LEVEL}}}]
#  envFrom: [{secretRef: {name: app-sec}}]
#  volumeMounts: [{name: c, mountPath: /config}]   volumes: [{name: c, configMap: {name: app-cfg}}]
k apply -f p.yaml
```

## Task 2 (etcdsnap)

```bash
ssh <cp>; sudo -i
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /root/m1b-etcd.db
etcdutl snapshot status /root/m1b-etcd.db -w table
```

## Task 3 (ingress)

```bash
k -n m1b-3 create ingress store-ing --class=traefik --rule="store.m1b.test/*=store:80"
```

## Task 4 (scdyn)

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: m1b-sc}
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Delete
```
Then create PVC `data` with `storageClassName: m1b-sc`, and a pod that mounts it.

## Task 5 (daemonset)

```bash
k -n m1b-5 create deploy logger --image=busybox:1.37 $do -- sleep 86400 > ds.yaml
# kind: DaemonSet; delete replicas/strategy/status; add under template.spec:
#   tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
k apply -f ds.yaml
```

## Task 6 (gateway)

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: gw, namespace: m1b-6}
spec: {gatewayClassName: traefik, listeners: [{name: http, protocol: HTTP, port: 8000}]}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: app-route, namespace: m1b-6}
spec: {parentRefs: [{name: gw}], hostnames: [app.m1b.test], rules: [{backendRefs: [{name: app, port: 80}]}]}
```

## Task 7 (kustomize)

```bash
mkdir -p ~/cka-labs/m1b-7/overlay && cat > ~/cka-labs/m1b-7/overlay/kustomization.yaml <<'Y'
resources: [../base]
namespace: m1b-7
namePrefix: mock-
labels: [{pairs: {env: mock}}]
replicas: [{name: web, count: 2}]
Y
k apply -k ~/cka-labs/m1b-7/overlay
```

## Task 8 (quota)

```bash
k -n m1b-8 describe rs -l app=report | tail -3     # must specify requests/limits
k -n m1b-8 set resources deploy report --requests=cpu=100m,memory=64Mi --limits=memory=128Mi
k -n m1b-8 set resources deploy batch --requests=cpu=150m,memory=32Mi    # 4x150m + 100m = 700m <= 800m
```

## Task 9 (kubeletstopped)

```bash
ssh <worker>; sudo -i; systemctl status kubelet; systemctl enable --now kubelet
```

