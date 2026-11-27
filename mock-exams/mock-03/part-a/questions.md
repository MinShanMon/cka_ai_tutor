# Mock part: mock-03/part-a

**Time:** 55 min · **Pass mark:** 66% · **Start:** `start-mock.sh mock-03 part-a` · **Score:** `score-mock.sh`

> One cluster stands in for several: each task's context (`cluster1`–`cluster4`) points at the same cluster, and every task has its own namespace. Still run the `use-context` line first, as you would in the exam.
> Tasks marked 🔧 break shared parts of the cluster, so they're set up only when you reach them: run `mock-task.sh <n>` first.

## Task 1 · 8% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
In namespace `m3a-1`, set Deployment `web`'s rolling update to `maxSurge: 2` and `maxUnavailable: 0`. Then update the image to `nginx:1.31-alpine` with change cause `mock update`, so that it shows in `kubectl rollout history`.

## Task 2 · 10% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
In namespace `m3a-2`, create ServiceAccount `monitor`. Give it read access (`get`, `list`, `watch`) to **nodes** through ClusterRole `m3a-2-node-viewer` and ClusterRoleBinding `m3a-2-node-viewer`. Make Deployment `agent` (it already exists) use ServiceAccount `monitor`.

## Task 3 · 12% · Troubleshooting

```bash
kubectl config use-context cluster4
```
In namespace `m3a-3`, Service `checkout` doesn't work: `wget http://checkout:8080` from pod `client` fails. Fix the **Service** only. The Deployment is correct.

## Task 4 · 10% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m3a-4`, StatefulSet `db` (3 replicas, `serviceName: db`) has no Service yet. Create the **headless** Service `db` (port 80, selector `app=db`) so that `db-1.db.m3a-4.svc.cluster.local` resolves.

## Task 5 · 10% · Storage

```bash
kubectl config use-context cluster1
```
Create StorageClass `m3a-5-default` (provisioner `rancher.io/local-path`, `WaitForFirstConsumer`) and make it the **only** default class. In namespace `m3a-5`, create PVC `nocls` (100Mi, RWO) **without** `storageClassName`. It must get StorageClass `m3a-5-default`. Create pod `user` (busybox:1.37, `sleep 3600`) mounting PVC `nocls` at `/data`, so the PVC becomes Bound.

## Task 6 · 14% · Troubleshooting

```bash
kubectl config use-context cluster4
```
`kubectl top` stopped working. Fix metrics-server in `kube-system` (don't reinstall it). Then write the name of the pod in namespace `m3a-6` that uses the most CPU to `~/cka-answers/m3a-6.txt`.

## Task 7 · 12% · Cluster Architecture

```bash
kubectl config use-context cluster3
```
Release `site` in namespace `m3a-7` runs chart podinfo 6.16.0. Upgrade it to **6.17.0** with `replicaCount=3`, keeping the other values. Then roll back to revision **1**.

## Task 8 · 12% · Services & Networking

```bash
kubectl config use-context cluster2
```
In namespace `m3a-8`, Services `a` and `b` exist. Create Ingress `ab` (class `traefik`) for host `ab.m3a.test`: `/a` → `a:80` and `/b` → `b:80` (Prefix). Add TLS for `ab.m3a.test` using Secret `ab-tls`, which you create from a self-signed certificate.

## Task 9 · 12% · Workloads & Scheduling

```bash
kubectl config use-context cluster1
```
Create PriorityClass `m3a-9-high` (value 500000). In namespace `m3a-9`, create Deployment `ha` (nginx:1.30-alpine, 2 replicas, label `app=ha`) that:
- uses PriorityClass `m3a-9-high`
- never puts two replicas on the same node
- tolerates the control-plane taint

