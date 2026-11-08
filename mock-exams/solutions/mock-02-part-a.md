# Solutions: mock-02/part-a

Don't open this until you've run `score-mock.sh`.

## Task 1 (hpa)

```bash
k -n m2a-1 set resources deploy cpu --requests=cpu=100m
k -n m2a-1 autoscale deploy cpu --min=1 --max=3 --cpu-percent=60    # creates autoscaling/v2
```

## Task 2 (crbuser)

```bash
k create clusterrole m2a-2-pv-reader --verb=get,list,watch --resource=persistentvolumes
k create clusterrolebinding m2a-2-pv-reader --clusterrole=m2a-2-pv-reader --user=auditor
```

## Task 3 (dnspolicy)

A pod's `dnsPolicy` can't be changed while it runs. Export it, set `dnsPolicy: ClusterFirst`, remove `dnsConfig`, and re-create it:
```bash
k -n m2a-3 get pod dnsapp -o yaml > p.yaml   # edit
k -n m2a-3 replace --force -f p.yaml
echo api.m2a-3.svc.cluster.local > ~/cka-answers/m2a-3.txt
```

## Task 4 (netpolns)

```bash
k label ns m2a-4-front team=frontend
```
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: deny-all, namespace: m2a-4}
spec: {podSelector: {}, policyTypes: [Ingress]}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-frontend, namespace: m2a-4}
spec:
  podSelector: {matchLabels: {app: backend}}
  policyTypes: [Ingress]
  ingress: [{from: [{namespaceSelector: {matchLabels: {team: frontend}}}], ports: [{protocol: TCP, port: 8080}]}]
```

## Task 5 (pvcexpand)

```bash
k patch sc m2a-5-sc -p '{"allowVolumeExpansion":true}'
k -n m2a-5 patch pvc grow -p '{"spec":{"resources":{"requests":{"storage":"300Mi"}}}}'
```

## Task 6 (pullOOM)

```bash
k -n m2a-6 set image deploy/worker init=busybox:1.37
k -n m2a-6 set resources deploy worker -c main --limits=memory=128Mi
```

## Task 7 (csr)

```bash
k certificate approve bob
k get csr bob -o jsonpath='{.status.certificate}' | base64 --decode > ~/cka-answers/m2a-7-bob.crt
k -n m2a-7 create rolebinding bob-view --clusterrole=view --user=bob
```

## Task 8 (gwsplit)

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: split, namespace: m2a-8}
spec:
  parentRefs: [{name: gw}]
  hostnames: [split.m2a.test]
  rules: [{backendRefs: [{name: v1, port: 80, weight: 70}, {name: v2, port: 80, weight: 30}]}]
```

## Task 9 (taint)

```bash
k taint node <w> env=prod:NoSchedule
# pod spec: nodeSelector: {kubernetes.io/hostname: <w>}
#           tolerations: [{key: env, operator: Equal, value: prod, effect: NoSchedule}]
```

