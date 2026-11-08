# Lab 05-05 · Troubleshoot: DNS failures (15 min) · DESTRUCTIVE (cluster DNS)

**Goal:** debug name resolution layer by layer: pod resolv.conf → kube-dns Service → CoreDNS pods → Corefile.
**Docs:** https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/ · https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/

## Task
Name resolution is broken in the cluster. Fix it so these all succeed:

```bash
kubectl -n t05 exec client -- nslookup kubernetes.default
kubectl -n t05 exec client -- wget -qO- -T3 http://backend.t05.svc.cluster.local
kubectl -n t05 exec deploy/app -- nslookup backend.t05.svc.cluster.local
kubectl -n t05 exec deploy/app -- wget -qO- -T3 http://backend
```

There are **three** separate problems: two cluster-wide and one in Deployment `app`.

**Rules:** keep the Service name `kube-dns` and its ports (53/UDP, 53/TCP). Don't reinstall CoreDNS.
Stuck? Run `reset-lab.sh 05 05`. It restores DNS for the following labs.
