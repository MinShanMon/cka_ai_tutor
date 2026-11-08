# Solution 05-14

```bash
ssh <cp>; sudo -i
crictl ps -a --name etcd                                 # Exited, attempts increasing
crictl logs $(crictl ps -a --name etcd -q | head -1) 2>&1 | tail -3
#   open /etc/kubernetes/pki/etcd/server.cert: no such file or directory
ls /etc/kubernetes/pki/etcd/                             # server.crt exists
vim /etc/kubernetes/manifests/etcd.yaml                  # --cert-file=/etc/kubernetes/pki/etcd/server.crt
# etcd now runs, but the API server still fails:
crictl logs $(crictl ps -a --name kube-apiserver -q | head -1) 2>&1 | grep 2379 | tail -1
#   dial tcp 127.0.0.1:2379: connect: connection refused
grep -E 'listen-client|advertise-client' /etc/kubernetes/manifests/etcd.yaml   # :2377 vs :2379
vim /etc/kubernetes/manifests/etcd.yaml                  # both listen-client-urls back to :2379
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key endpoint health
exit; exit; k get nodes
```

etcd ports:

| Port | Used for |
|---|---|
| **2379** | Clients, i.e. the API server |
| **2380** | Peers, i.e. other etcd members |
| **2381** | Metrics / health; the liveness probe uses it |

The etcd certificates are in `/etc/kubernetes/pki/etcd/`.
