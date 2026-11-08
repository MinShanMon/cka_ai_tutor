# Solutions: mock-03/part-b

Don't open this until you've run `score-mock.sh`.

## Task 1 (job)

```bash
k -n m3b-1 create job calc --image=busybox:1.37 $do -- sh -c 'echo ok' > j.yaml   # add completions: 6, parallelism: 3, backoffLimit: 3
k apply -f j.yaml
```

## Task 2 (emptydir)

```yaml
apiVersion: v1
kind: Pod
metadata: {name: duo, namespace: m3b-2}
spec:
  volumes: [{name: s, emptyDir: {medium: Memory, sizeLimit: 32Mi}}]
  containers:
  - {name: w, image: busybox:1.37, command: ["sh","-c","while true; do date > /shared/now; sleep 2; done"], volumeMounts: [{name: s, mountPath: /shared}]}
  - {name: r, image: busybox:1.37, command: [sleep, "3600"], volumeMounts: [{name: s, mountPath: /shared}]}
```

## Task 3 (gwcanary)

```bash
k -n m3b-3 patch gateway gw --type=json -p='[{"op":"replace","path":"/spec/listeners/0/allowedRoutes/namespaces/from","value":"All"}]'
```
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: canary, namespace: m3b-3-team}
spec:
  parentRefs: [{name: gw, namespace: m3b-3}]
  hostnames: [canary.m3b.test]
  rules:
  - matches: [{headers: [{name: X-Version, value: beta}]}]
    backendRefs: [{name: beta, port: 80}]
  - backendRefs: [{name: stable, port: 80}]
```

## Task 4 (crd)

```bash
k explain database.spec
cat <<Y | k apply -f -
apiVersion: mock.cka.io/v1
kind: Database
metadata: {name: orders, namespace: m3b-4}
spec: {engine: postgres, replicas: 3}
Y
k get crd -o jsonpath='{range .items[?(@.spec.group=="mock.cka.io")]}{.metadata.name}{"\n"}{end}' > ~/cka-answers/m3b-4-crds.txt
```

## Task 5 (netpolegress)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: app-egress, namespace: m3b-5}
spec:
  podSelector: {matchLabels: {app: app}}
  policyTypes: [Egress]
  egress:
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}, podSelector: {matchLabels: {k8s-app: kube-dns}}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
  - to: [{podSelector: {matchLabels: {app: db}}}]
    ports: [{protocol: TCP, port: 5432}]
```

## Task 6 (pending)

```bash
k -n m3b-6 set resources deploy big --requests=cpu=100m
k -n m3b-6 get pvc state -o yaml > pvc.yaml     # storageClassName: local-path; strip status/uid/resourceVersion
k -n m3b-6 delete pvc state && k apply -f pvc.yaml
```

## Task 7 (etcdsnap)

```bash
ssh <cp>; sudo -i
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /root/m3b-etcd.db
etcdutl snapshot status /root/m3b-etcd.db -w table
```

## Task 8 (kubeletconfig)

```bash
ssh <worker>; sudo -i; journalctl -u kubelet -e | tail     # unable to load client CA file /etc/kubernetes/pki/ca.pem
sed -i 's#ca.pem#ca.crt#' /var/lib/kubelet/config.yaml && systemctl restart kubelet
```

## Task 9 (apiflag)

```bash
ssh <cp>; sudo -i
crictl ps -a --name kube-apiserver; crictl logs <id> 2>&1 | tail -2    # unknown flag: --service-cluster-ip-ranges
sed -i 's#--service-cluster-ip-ranges=#--service-cluster-ip-range=#' /etc/kubernetes/manifests/kube-apiserver.yaml
```

