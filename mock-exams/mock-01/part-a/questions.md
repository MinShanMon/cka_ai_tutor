# Mock part: mock-01/part-a

**Time:** 55 min · **Pass mark:** 66% · **Start:** `start-mock.sh mock-01 part-a` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 6% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `m1a-1`, Deployment `api` runs `nginx:1.30-alpine`. Scale it to **4** replicas, update the image to `nginx:1.31-alpine`, then **roll back** to the previous revision. At the end: 4 replicas running `nginx:1.30-alpine`.

## Task 2 · 8% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
In namespace `m1a-2`:
- Create ServiceAccount `deployer`.
- Create Role `deployer-role` that allows `get`, `list`, `create`, `update` on `deployments`.
- Bind Role `deployer-role` to ServiceAccount `deployer` with RoleBinding `deployer-rb`.
- Write the output of `kubectl auth can-i delete deployments -n m1a-2 --as=system:serviceaccount:m1a-2:deployer` to `~/cka-answers/m1a-2.txt`.

## Task 3 · 10% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m1a-3`, Deployment `shop` is in CrashLoopBackOff. Find out why and fix it so that it serves the default nginx page on port 80. Don't change the image.

## Task 4 · 8% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m1a-4`, Deployment `web` (port 80) exists. Create ClusterIP Service `web-svc` (port 80 → 80) and NodePort Service `web-np` (port 80 → 80, nodePort **30281**).

## Task 5 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m1a-5`, pod `db` (label `app=db`) listens on TCP 5432. Create NetworkPolicy `db-allow` so that **only** pods labelled `role=api` in this namespace can connect to it on 5432. Pod `other` must be blocked.

## Task 6 · 10% · Storage

```bash
kubectl config use-context cluster1
```
Create PersistentVolume `m1a-6-pv` with 1Gi, `ReadWriteOnce`, reclaim policy `Retain`, StorageClass `slow` and hostPath `/mnt/m1a-6`. In namespace `m1a-6`, create PVC `m1a-6-pvc` (500Mi, RWO, class `slow`) and pod `storage-pod` (nginx:1.30-alpine) that mounts PVC `m1a-6-pvc` at `/usr/share/nginx/html`.

## Task 7 · 14% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m1a-7`, Service `checkout` doesn't work: `wget http://checkout:8080` from pod `client` fails. Fix the **Service** only. The Deployment is correct.

## Task 8 · 12% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
Add the Helm repo `podinfo` (`https://stefanprodan.github.io/podinfo`) and install chart `podinfo/podinfo` version **6.16.0** as release `metrics` in namespace `m1a-8`, with `replicaCount=2`.

## Task 9 · 10% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
Label the **first worker node** (`kubectl get nodes`) with `m1a=gold`. In namespace `m1a-9`, create pod `pinned` (nginx:1.30-alpine) that can **only** run on nodes with the label `m1a=gold`.

## Task 10 · 10% · Troubleshooting

```bash
kubectl config use-context cluster4
```
Write the name of the pod in namespace `m1a-10` that uses the most CPU to `~/cka-answers/m1a-10.txt`.

