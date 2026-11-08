# Solutions: mock-03/part-a

Don't open this until you've run `score-mock.sh`.

## Task 1 (strategy)

```bash
k -n m3a-1 patch deploy web -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":2,"maxUnavailable":0}}}}'
k -n m3a-1 set image deploy/web nginx=nginx:1.31-alpine
k -n m3a-1 annotate deploy/web kubernetes.io/change-cause="mock update" --overwrite
```

## Task 2 (saclusterrole)

```bash
k -n m3a-2 create sa monitor
k create clusterrole m3a-2-node-viewer --verb=get,list,watch --resource=nodes
k create clusterrolebinding m3a-2-node-viewer --clusterrole=m3a-2-node-viewer --serviceaccount=m3a-2:monitor
k -n m3a-2 set serviceaccount deploy agent monitor
```

## Task 3 (svcsel)

There are two bugs: the selector `app: check-out` should be `app: checkout`, and `targetPort` should be 9090, the port the container listens on.
```bash
k -n m3a-3 patch svc checkout --type=merge -p '{"spec":{"selector":{"app":"checkout"}}}'
k -n m3a-3 patch svc checkout --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":9090}]'
```

## Task 4 (headless)

```bash
k -n m3a-4 create service clusterip db --clusterip=None --tcp=80:80
```

## Task 5 (scdefault)

```bash
k patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
# StorageClass m3a-5-default with annotation storageclass.kubernetes.io/is-default-class: "true", then the PVC + pod
```

## Task 6 (metricsbroken)

```bash
k -n kube-system logs deploy/metrics-server | tail -3     # x509: cannot validate certificate
k -n kube-system patch deploy metrics-server --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
k top pods -n m3a-6 --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > ~/cka-answers/m3a-6.txt
```

## Task 7 (helmrollback)

```bash
helm -n m3a-7 upgrade site podinfo/podinfo --version 6.17.0 --reuse-values --set replicaCount=3
helm -n m3a-7 rollback site 1
```

## Task 8 (ingresstls)

```bash
openssl req -x509 -nodes -newkey rsa:2048 -days 30 -keyout k.pem -out c.pem -subj "/CN=ab.m3a.test" -addext "subjectAltName=DNS:ab.m3a.test"
k -n m3a-8 create secret tls ab-tls --cert=c.pem --key=k.pem
k -n m3a-8 create ingress ab --class=traefik --rule="ab.m3a.test/a*=a:80,tls=ab-tls" --rule="ab.m3a.test/b*=b:80"
```

## Task 9 (antiaff)

```bash
k create priorityclass m3a-9-high --value=500000
# deployment template.spec: priorityClassName: m3a-9-high
#   tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
#   affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution:
#   - {labelSelector: {matchLabels: {app: ha}}, topologyKey: kubernetes.io/hostname}
```

