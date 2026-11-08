# Sprint: sprint-03

**Time:** 50 min · **Pass mark:** 66% · **Start:** `start-mock.sh sprint-03 ` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 8% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `s3-1`, create CronJob `reporter` (busybox:1.37, command `date`) with schedule `@hourly`. Keep **3** successful and **1** failed Job, and forbid concurrent runs. Then start it once **now**, as Job `reporter-now`.

## Task 2 · 12% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
Add the Helm repo `podinfo` (`https://stefanprodan.github.io/podinfo`) and install chart `podinfo/podinfo` version **6.16.0** as release `web` in namespace `s3-2`, with `replicaCount=2`.

## Task 3 · 8% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `s3-3`, StatefulSet `db` (3 replicas, `serviceName: db`) has no Service yet. Create the **headless** Service `db` (port 80, selector `app=db`) so that `db-1.db.s3-3.svc.cluster.local` resolves.

## Task 4 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `s3-4`, pod `backend` listens on 8080. Deny **all** ingress to pods in `s3-4` (policy `deny-all`). Then allow traffic to `backend` on 8080 **only from namespaces labelled `team=frontend`** (policy `allow-frontend`). Label namespace `s3-4-front` accordingly. Namespace `s3-4-other` must stay blocked.

## Task 5 · 10% · Storage

```bash
kubectl config use-context cluster1
```
In namespace `s3-5`, PVC `grow` (100Mi) uses StorageClass `s3-5-sc`. Expand it to **300Mi**. Enable whatever the class needs for that first.

## Task 6 · 12% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `s3-6`, Service `checkout` doesn't work: `wget http://checkout:8080` from pod `client` fails. Fix the **Service** only. The Deployment is correct.

## Task 7 · 10% · Troubleshooting

```bash
kubectl config use-context cluster4
```
Write the name of the pod in namespace `s3-7` that uses the most CPU to `~/cka-answers/s3-7.txt`.

## Task 8 · 12% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
Drain the **first worker node** for maintenance (pods in namespace `s3-8` include a bare pod, which may be deleted), then make it schedulable again. Deployment `s3-8/web` must end with 3/3 ready pods.

## Task 9 · 16% · Troubleshooting 🔧 run `mock-task.sh 9` first

```bash
kubectl config use-context cluster4
```
New pods in the cluster stay `Pending` without any events. Deployment `s3-9/web` must reach 2/2 ready pods. Fix the cause on the control-plane node.

