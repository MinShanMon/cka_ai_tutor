# Mock part: mock-01/part-b

**Time:** 55 min · **Pass mark:** 66% · **Start:** `start-mock.sh mock-01 part-b` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 8% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `m1b-1`:
- Create ConfigMap `app-cfg` with `LEVEL=debug`.
- Create Secret `app-sec` with `DB_PASS=Pa55w0rd`.
- Create pod `cfg-pod` (busybox:1.37, `sleep 3600`) with env var `LOG_LEVEL` from key `LEVEL` of ConfigMap `app-cfg`, and **all** keys of Secret `app-sec` as env vars. Also mount ConfigMap `app-cfg` at `/config`.

## Task 2 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
On the control-plane node, save an etcd snapshot to `/root/m1b-etcd.db`. The etcd certificates are in `/etc/kubernetes/pki/etcd/`. The snapshot must pass `etcdutl snapshot status`.

## Task 3 · 10% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m1b-3`, Service `store` (port 80) exists. Create Ingress `store-ing` (IngressClass `traefik`) that routes host `store.m1b.test`, path `/` (Prefix), to `store:80`.

## Task 4 · 8% · Storage

```bash
kubectl config use-context cluster1
```
Create StorageClass `m1b-sc` (provisioner `rancher.io/local-path`, `volumeBindingMode: WaitForFirstConsumer`, reclaim `Delete`). In namespace `m1b-4`, create PVC `data` (200Mi, RWO) using StorageClass `m1b-sc`, and pod `user` (busybox:1.37, `sleep 3600`) mounting PVC `data` at `/data`. The PVC must become Bound.

## Task 5 · 10% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `m1b-5`, create DaemonSet `logger` (busybox:1.37, `sleep 86400`) that runs a pod on **every** node, including the control plane.

## Task 6 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m1b-6`, create Gateway `gw` (GatewayClass `traefik`, listener `http`, HTTP, port **8000**) and HTTPRoute `app-route` that sends host `app.m1b.test` to Service `app:80`.

## Task 7 · 12% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
A Kustomize base is in `~/cka-labs/m1b-7/base`. Create an overlay in `~/cka-labs/m1b-7/overlay` that deploys it into namespace `m1b-7` with name prefix `mock-`, **2** replicas of Deployment `web` and the label `env=mock`. Apply it with `kubectl apply -k`.

## Task 8 · 15% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m1b-8`, Deployment `report` has 0 pods and `batch` has fewer than its 4 replicas. **Don't change the ResourceQuota.** Give `report` requests `cpu: 100m, memory: 64Mi` and a memory limit of `128Mi`. Lower `batch`'s CPU request so that all 4 replicas fit.

## Task 9 · 15% · Troubleshooting 🔧 run `mock-task.sh 9` first

```bash
kubectl config use-context cluster4
```
The **first worker node** (`kubectl get nodes`) is `NotReady`. Bring it back to `Ready`, and make sure the fix survives a reboot.

