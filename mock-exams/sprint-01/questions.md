# Sprint: sprint-01

**Time:** 50 min · **Pass mark:** 66% · **Start:** `start-mock.sh sprint-01 ` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
In namespace `s1-1`:
- Create ServiceAccount `deployer`.
- Create Role `deployer-role` that allows `get`, `list`, `create`, `update` on `deployments`.
- Bind Role `deployer-role` to ServiceAccount `deployer` with RoleBinding `deployer-rb`.
- Write the output of `kubectl auth can-i delete deployments -n s1-1 --as=system:serviceaccount:s1-1:deployer` to `~/cka-answers/s1-1.txt`.

## Task 2 · 8% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `s1-2`, Deployment `web` runs `nginx:1.30-alpine`. Scale it to **4** replicas, update the image to `nginx:1.31-alpine`, then **roll back** to the previous revision. At the end: 4 replicas running `nginx:1.30-alpine`.

## Task 3 · 10% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `s1-3`, Deployment `web` (port 80) exists. Create ClusterIP Service `web-svc` (port 80 → 80) and NodePort Service `web-np` (port 80 → 80, nodePort **30391**).

## Task 4 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `s1-4`, pod `db` (label `app=db`) listens on TCP 5432. Create NetworkPolicy `db-allow` so that **only** pods labelled `role=api` in this namespace can connect to it on 5432. Pod `other` must be blocked.

## Task 5 · 10% · Storage

```bash
kubectl config use-context cluster1
```
Create PersistentVolume `s1-5-pv` with 1Gi, `ReadWriteOnce`, reclaim policy `Retain`, StorageClass `manual` and hostPath `/mnt/s1-5`. In namespace `s1-5`, create PVC `s1-5-pvc` (500Mi, RWO, class `manual`) and pod `storage-pod` (nginx:1.30-alpine) that mounts PVC `s1-5-pvc` at `/usr/share/nginx/html`.

## Task 6 · 14% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `s1-6`, Deployment `shop` is in CrashLoopBackOff. Find out why and fix it so that it serves the default nginx page on port 80. Don't change the image.

## Task 7 · 12% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `s1-7`, pod `dnsapp` can't resolve cluster names. Fix it so that `nslookup api.s1-7.svc.cluster.local` works inside it. Write the FQDN of Service `api` to `~/cka-answers/s1-7.txt`.

## Task 8 · 10% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `s1-8`, Deployment `web` exists. Create an **autoscaling/v2** HPA `web`: min 2, max 5, average CPU utilisation 70%. Give the Deployment a CPU request of `100m` if it has none.

## Task 9 · 14% · Troubleshooting 🔧 run `mock-task.sh 9` first

```bash
kubectl config use-context cluster4
```
The **first worker node** (`kubectl get nodes`) is `NotReady`. Bring it back to `Ready`, and make sure the fix survives a reboot.

