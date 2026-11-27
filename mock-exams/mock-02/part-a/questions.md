# Mock part: mock-02/part-a

**Time:** 55 min · **Pass mark:** 66% · **Start:** `start-mock.sh mock-02 part-a` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 8% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `m2a-1`, Deployment `cpu` exists. Create an **autoscaling/v2** HPA `cpu`: min 1, max 3, average CPU utilisation 60%. Give the Deployment a CPU request of `100m` if it has none.

## Task 2 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
Create ClusterRole `m2a-2-pv-reader` allowing `get`, `list`, `watch` on `persistentvolumes`, and ClusterRoleBinding `m2a-2-pv-reader` granting it to **user** `auditor`.

## Task 3 · 12% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m2a-3`, pod `dnsapp` can't resolve cluster names. Fix it so that `nslookup api.m2a-3.svc.cluster.local` works inside it. Write the FQDN of Service `api` to `~/cka-answers/m2a-3.txt`.

## Task 4 · 10% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m2a-4`, pod `backend` listens on 8080. Deny **all** ingress to pods in `m2a-4` (policy `deny-all`). Then allow traffic to `backend` on 8080 **only from namespaces labelled `team=frontend`** (policy `allow-frontend`). Label namespace `m2a-4-front` accordingly. Namespace `m2a-4-other` must stay blocked.

## Task 5 · 10% · Storage

```bash
kubectl config use-context cluster1
```
In namespace `m2a-5`, PVC `grow` (100Mi) uses StorageClass `m2a-5-sc`. Expand it to **300Mi**. Enable whatever the class needs for that first.

## Task 6 · 12% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m2a-6`, Deployment `worker` never becomes ready. Its init container should use `busybox:1.37`, and the main container needs a memory limit of `128Mi`. Fix both.

## Task 7 · 12% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
CSR `bob` is waiting (key and CSR are in `~/cka-labs/m2a-7/`). Approve it and save the issued certificate, PEM-decoded, to `~/cka-answers/m2a-7-bob.crt`. Then let user `bob` **view** (read-only) everything in namespace `m2a-7` with RoleBinding `bob-view`, using the built-in `view` ClusterRole.

## Task 8 · 14% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m2a-8`, Gateway `gw` exists. Create HTTPRoute `split` for host `split.m2a.test` that sends **70%** of traffic to Service `v1:80` and **30%** to Service `v2:80`.

## Task 9 · 12% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
Taint the **first worker node** with `env=prod:NoSchedule`. In namespace `m2a-9`, create pod `tolerant` (busybox:1.37, `sleep 3600`) that tolerates the taint `env=prod:NoSchedule` and is pinned to the first worker node by `kubernetes.io/hostname`. **Leave the taint in place.**

