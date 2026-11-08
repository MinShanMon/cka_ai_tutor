# Mock part: mock-03/part-b

**Time:** 55 min · **Pass mark:** 66% · **Start:** `start-mock.sh mock-03 part-b` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 8% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `m3b-1`, create Job `calc` (busybox:1.37, `sh -c 'echo ok'`) that must succeed **6** times, running **3** pods in parallel, with `backoffLimit: 3`.

## Task 2 · 10% · Storage

```bash
kubectl config use-context cluster1
```
In namespace `m3b-2`, create pod `duo` with two busybox:1.37 containers that share an **emptyDir** (medium Memory, sizeLimit 32Mi) at `/shared`. Container `w` runs `sh -c 'while true; do date > /shared/now; sleep 2; done'`; container `r` runs `sleep 3600`.

## Task 3 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
Gateway `gw` in namespace `m3b-3` only accepts routes from its own namespace. Change it to accept routes from **all** namespaces. In namespace `m3b-3-team`, create HTTPRoute `canary` attached to `m3b-3/gw` for host `canary.m3b.test`: requests with header `X-Version: beta` go to `beta:80`, everything else to `stable:80` (both Services are in `m3b-3-team`).

## Task 4 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
A CRD for kind `Database` (group `mock.cka.io`) is installed. In namespace `m3b-4`, create a `Database` named `orders` with `spec.engine: postgres` and `spec.replicas: 3`. Write the names of all CRDs in group `mock.cka.io` to `~/cka-answers/m3b-4-crds.txt`.

## Task 5 · 10% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m3b-5`, restrict **egress** from pod `app` (label `app=app`) with NetworkPolicy `app-egress`. Allow only DNS (UDP+TCP 53 to kube-dns in kube-system) and TCP 5432 to pod `db` (label `app=db`) in the same namespace. `app` → `web:80` must be blocked.

## Task 6 · 12% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m3b-6`, Deployments `big` and `stateful` are stuck in Pending. Fix `big` by setting its CPU request to `100m`. Fix `stateful` so that its PVC `state` (keep the name) binds, using an existing StorageClass.

## Task 7 · 12% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
On the control-plane node, save an etcd snapshot to `/root/m3b-etcd.db`. The etcd certificates are in `/etc/kubernetes/pki/etcd/`. The snapshot must pass `etcdutl snapshot status`.

## Task 8 · 12% · Troubleshooting 🔧 run `mock-task.sh 8` first

```bash
kubectl config use-context cluster4
```
The **first worker node** went `NotReady` after someone edited the kubelet configuration. Find and fix the problem.

## Task 9 · 14% · Troubleshooting 🔧 run `mock-task.sh 9` first

```bash
kubectl config use-context cluster4
```
`kubectl` no longer works after a change to the kube-apiserver static pod. Fix it on the control-plane node.

