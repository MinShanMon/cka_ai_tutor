# Mock part: mock-02/part-b

**Time:** 55 min · **Pass mark:** 66% · **Start:** `start-mock.sh mock-02 part-b` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 8% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `m2b-1`, create CronJob `backup` (busybox:1.37, command `date`) with schedule `@daily`. Keep **3** successful and **1** failed Job, and forbid concurrent runs. Then start it once **now**, as Job `backup-now`.

## Task 2 · 10% · Storage

```bash
kubectl config use-context cluster1
```
Two PVs with class `manual` exist: `m2b-2-small` (600Mi) and `m2b-2-big` (2Gi). In namespace `m2b-2`, create PVC `claim` (500Mi, RWO, class `manual`) that binds to **`m2b-2-big`**.

## Task 3 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
On the control plane, create a kubeadm bootstrap token with TTL **3h** and description `m2b-3`. Write the cluster CA's `--discovery-token-ca-cert-hash` value (`sha256:...`) to `~/cka-answers/m2b-3-hash.txt`.

## Task 4 · 12% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
On the **first worker node**, create static pod `m2b-static` (nginx:1.30-alpine) so that the kubelet runs it by itself. It shows up in the API as `m2b-static-<node>`.

## Task 5 · 10% · Services & Networking

```bash
kubectl config use-context cluster2
```
Make the name `db.m2b.local` resolve to `10.20.30.40` for all pods in the cluster, using the CoreDNS `hosts` plugin with `fallthrough`. Normal cluster DNS must keep working.

## Task 6 · 12% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m2b-6`, Deployments `big` and `stateful` are stuck in Pending. Fix `big` by setting its CPU request to `100m`. Fix `stateful` so that its PVC `state` (keep the name) binds, using an existing StorageClass.

## Task 7 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
Drain the **first worker node** for maintenance (pods in namespace `m2b-7` include a bare pod, which may be deleted), then make it schedulable again. Deployment `m2b-7/web` must end with 3/3 ready pods.

## Task 8 · 13% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m2b-8`:
1. Save the logs of the **previous** (crashed) instance of pod `crasher` to `~/cka-answers/m2b-8-prev.log`.
2. Save only the lines containing `ERROR` from container `sidecar` of pod `app` to `~/cka-answers/m2b-8-err.log`.

## Task 9 · 15% · Troubleshooting 🔧 run `mock-task.sh 9` first

```bash
kubectl config use-context cluster4
```
New pods in the cluster stay `Pending` without any events. Deployment `m2b-9/web` must reach 2/2 ready pods. Fix the cause on the control-plane node.

