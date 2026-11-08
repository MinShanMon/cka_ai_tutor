# Solutions: sprint-03

Don't open this until you've run `score-mock.sh`.

## Task 1 (cronjob)

```bash
k -n s3-1 create cronjob reporter --image=busybox:1.37 --schedule='@hourly' $do -- date > cj.yaml
# spec: successfulJobsHistoryLimit: 3, failedJobsHistoryLimit: 1, concurrencyPolicy: Forbid
k apply -f cj.yaml && k -n s3-1 create job reporter-now --from=cronjob/reporter
```

## Task 2 (helminstall)

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo && helm repo update
helm install web podinfo/podinfo -n s3-2 --version 6.16.0 --set replicaCount=2
```

## Task 3 (headless)

```bash
k -n s3-3 create service clusterip db --clusterip=None --tcp=80:80
```

## Task 4 (netpolns)

```bash
k label ns s3-4-front team=frontend
```
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: deny-all, namespace: s3-4}
spec: {podSelector: {}, policyTypes: [Ingress]}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-frontend, namespace: s3-4}
spec:
  podSelector: {matchLabels: {app: backend}}
  policyTypes: [Ingress]
  ingress: [{from: [{namespaceSelector: {matchLabels: {team: frontend}}}], ports: [{protocol: TCP, port: 8080}]}]
```

## Task 5 (pvcexpand)

```bash
k patch sc s3-5-sc -p '{"allowVolumeExpansion":true}'
k -n s3-5 patch pvc grow -p '{"spec":{"resources":{"requests":{"storage":"300Mi"}}}}'
```

## Task 6 (svcsel)

There are two bugs: the selector `app: check-out` should be `app: checkout`, and `targetPort` should be 9090, the port the container listens on.
```bash
k -n s3-6 patch svc checkout --type=merge -p '{"spec":{"selector":{"app":"checkout"}}}'
k -n s3-6 patch svc checkout --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":9090}]'
```

## Task 7 (topcpu)

```bash
k top pods -n s3-7 --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > ~/cka-answers/s3-7.txt
```

## Task 8 (drain)

```bash
k drain <worker> --ignore-daemonsets --delete-emptydir-data --force
k uncordon <worker>
```

## Task 9 (schedbroken)

```bash
k -n kube-system logs kube-scheduler-<cp> | tail -2      # scheduler.kubeconfig: no such file
ssh <cp>; sudo -i; sed -i 's#scheduler.kubeconfig#scheduler.conf#' /etc/kubernetes/manifests/kube-scheduler.yaml
```

