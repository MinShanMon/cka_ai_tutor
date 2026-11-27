# Sprint: sprint-02

**Time:** 50 min · **Pass mark:** 66% · **Start:** `start-mock.sh sprint-02 ` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 10% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `s2-1`:
- Create ConfigMap `app-cfg` with `LEVEL=debug`.
- Create Secret `app-sec` with `DB_PASS=Pa55w0rd`.
- Create pod `cfg-pod` (busybox:1.37, `sleep 3600`) with env var `LOG_LEVEL` from key `LEVEL` of ConfigMap `app-cfg`, and **all** keys of Secret `app-sec` as env vars. Also mount ConfigMap `app-cfg` at `/config`.

## Task 2 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
In namespace `s2-2`, create ServiceAccount `monitor`. Give it read access (`get`, `list`, `watch`) to **nodes** through ClusterRole `s2-2-node-viewer` and ClusterRoleBinding `s2-2-node-viewer`. Make Deployment `agent` (it already exists) use ServiceAccount `monitor`.

## Task 3 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `s2-3`, Service `store` (port 80) exists. Create Ingress `store-ing` (IngressClass `traefik`) that routes host `shop.s2.test`, path `/` (Prefix), to `store:80`.

## Task 4 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `s2-4`, create Gateway `gw` (GatewayClass `traefik`, listener `http`, HTTP, port **8000**) and HTTPRoute `app-route` that sends host `app.s2.test` to Service `app:80`.

## Task 5 · 10% · Storage

```bash
kubectl config use-context cluster1
```
Create StorageClass `s2-fast` (provisioner `rancher.io/local-path`, `volumeBindingMode: WaitForFirstConsumer`, reclaim `Delete`). In namespace `s2-5`, create PVC `data` (200Mi, RWO) using StorageClass `s2-fast`, and pod `user` (busybox:1.37, `sleep 3600`) mounting PVC `data` at `/data`. The PVC must become Bound.

## Task 6 · 10% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `s2-6`, Deployment `worker` never becomes ready. Its init container should use `busybox:1.37`, and the main container needs a memory limit of `128Mi`. Fix both.

## Task 7 · 10% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `s2-7`, Deployment `report` has 0 pods and `batch` has fewer than its 4 replicas. **Don't change the ResourceQuota.** Give `report` requests `cpu: 100m, memory: 64Mi` and a memory limit of `128Mi`. Lower `batch`'s CPU request so that all 4 replicas fit.

## Task 8 · 10% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
On the **first worker node**, create static pod `s2-static` (nginx:1.30-alpine) so that the kubelet runs it by itself. It shows up in the API as `s2-static-<node>`.

## Task 9 · 16% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
On the control-plane node, save an etcd snapshot to `/root/s2-etcd.db`. The etcd certificates are in `/etc/kubernetes/pki/etcd/`. The snapshot must pass `etcdutl snapshot status`.

