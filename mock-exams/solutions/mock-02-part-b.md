# Solutions: mock-02/part-b

Don't open this until you've run `score-mock.sh`.

## Task 1 (cronjob)

```bash
k -n m2b-1 create cronjob backup --image=busybox:1.37 --schedule='@daily' $do -- date > cj.yaml
# spec: successfulJobsHistoryLimit: 3, failedJobsHistoryLimit: 1, concurrencyPolicy: Forbid
k apply -f cj.yaml && k -n m2b-1 create job backup-now --from=cronjob/backup
```

## Task 2 (pvname)

PVC with `spec.volumeName: m2b-2-big`. Without it, the binder picks the smallest PV that fits, which is `m2b-2-small`.

## Task 3 (tokenhash)

```bash
ssh <cp> sudo kubeadm token create --ttl 3h --description m2b-3
ssh <cp> "sudo openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //'"
echo sha256:<hex> > ~/cka-answers/m2b-3-hash.txt
```

## Task 4 (static)

```bash
k run m2b-static --image=nginx:1.30-alpine $do > m2b-static.yaml
ssh <worker>; sudo -i; grep staticPodPath /var/lib/kubelet/config.yaml
cat > /etc/kubernetes/manifests/m2b-static.yaml    # paste
```

## Task 5 (corednshosts)

```bash
k -n kube-system edit cm coredns     # inside .:53 { ... } add:
#   hosts {
#      10.20.30.40 db.m2b.local
#      fallthrough
#   }
k -n kube-system rollout restart deploy coredns
```

## Task 6 (pending)

```bash
k -n m2b-6 set resources deploy big --requests=cpu=100m
k -n m2b-6 get pvc state -o yaml > pvc.yaml     # storageClassName: local-path; strip status/uid/resourceVersion
k -n m2b-6 delete pvc state && k apply -f pvc.yaml
```

## Task 7 (drain)

```bash
k drain <worker> --ignore-daemonsets --delete-emptydir-data --force
k uncordon <worker>
```

## Task 8 (logs)

```bash
k -n m2b-8 logs crasher --previous > ~/cka-answers/m2b-8-prev.log
k -n m2b-8 logs app -c sidecar | grep ERROR > ~/cka-answers/m2b-8-err.log
```

## Task 9 (schedbroken)

```bash
k -n kube-system logs kube-scheduler-<cp> | tail -2      # scheduler.kubeconfig: no such file
ssh <cp>; sudo -i; sed -i 's#scheduler.kubeconfig#scheduler.conf#' /etc/kubernetes/manifests/kube-scheduler.yaml
```

