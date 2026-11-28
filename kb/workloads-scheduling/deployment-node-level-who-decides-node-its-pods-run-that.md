---
question: "Is a Deployment node-level? Who decides which node its pods run on, and how is that different from a DaemonSet?"
domain: workloads-scheduling
tags: deployment, daemonset, scheduler, replicaset, nodename, one pod per node, namespace-scoped, cluster-scoped, placement
k8s: "1.37"
source: model (cluster offline, not re-tested)
refs: https://kubernetes.io/docs/concepts/workloads/controllers/deployment/, https://kubernetes.io/docs/concepts/workloads/controllers/daemonset/, https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/, https://kubernetes.io/docs/concepts/scheduling-eviction/topology-spread-constraints/#internal-default-constraints
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 4
---

# Is a Deployment node-level? Who decides which node its pods run on, and how is that different from a DaemonSet?

## Answer
**No.** A Deployment is a **namespace-scoped** object that only says "keep N pods like this template running". It doesn't know or care about nodes. Placement is the **scheduler's** job, done **pod by pod**.

Kubernetes objects have only **two scopes**. "Node level" isn't one of them:
| Scope | Lives in | Examples | `k api-resources` NAMESPACED |
|---|---|---|---|
| **Namespaced** | one namespace | Deployment, ReplicaSet, Pod, Service, ConfigMap, Secret, PVC, DaemonSet, Role | `true` |
| **Cluster-scoped** | the whole cluster | Node, Namespace, PersistentVolume, StorageClass, ClusterRole, PriorityClass | `false` |

A Deployment's pods can run on **any node** in the cluster, but the Deployment object itself belongs to **one namespace**.

```
Deployment spread (replicas: 2, template)
   └─► ReplicaSet spread-xxxx  "keep 2 pods"
         └─► creates Pod 1, Pod 2   (spec.nodeName empty → Pending)
               └─► kube-scheduler: filter + score per pod → sets spec.nodeName
                     └─► kubelet on that node starts the container
```
### With no node rules at all: what "appropriate" means
The scheduler still runs, with only its built-in checks:

| Step | Built-in check | Example |
|---|---|---|
| Filter | node is Ready and schedulable (not cordoned) | `k cordon` → skipped |
| Filter | taints the pod doesn't tolerate | control plane (`NoSchedule`) → skipped |
| Filter | enough free CPU/memory for the pod's **requests** | `Insufficient cpu` → skipped |
| Filter | hostPort free, volumes attachable/in the same zone | |
| Score | least-allocated / balanced resources | emptier node wins |
| Score | default topology spreading (soft) | replicas of one Deployment tend to spread across nodes and zones |
| Score | image already on the node | small bonus |

The result: on a normal cluster, pods go to a **Ready worker with room**, and replicas **usually** spread out. That isn't guaranteed (the default spreading is `ScheduleAnyway`). If no node passes the filter, the pod is `Pending` with `FailedScheduling`, and the event says why.

By default the scheduler may put **several replicas on the same node**. Nothing in a Deployment spreads them. That's why lab 02-04 Q4 adds pod anti-affinity.

| | Deployment | DaemonSet |
|---|---|---|
| You set | `replicas: N` | no replicas field |
| Pod count | N, anywhere | **one per (matching) node**, automatically |
| New node joins | nothing happens | a pod is added there |
| Placement | scheduler + your rules (nodeSelector, affinity, taints) | one pod per eligible node, still filtered by nodeSelector/affinity/tolerations |
| Use for | apps (web, API) | node agents (log shipper, CNI, kube-proxy, monitoring) |

So "one pod per node" can be done in two ways:
- a **DaemonSet** (always every node, the count follows the nodes), or
- a **Deployment + required podAntiAffinity on hostname** (at most one per node, but the count is fixed by `replicas`, and extras stay Pending).

## How to find it in the exam
1. `k api-resources | grep -E 'deployments|daemonsets|nodes'`: the NAMESPACED column shows `true` for deployments/daemonsets and `false` for nodes.
2. `k explain deploy.spec` has `replicas`, while `k explain ds.spec` has none.
3. `k get pods -o wide` shows the NODE column, chosen by the scheduler.
4. `k create deploy` exists, but there's no `k create daemonset`. Generate a Deployment with `$do`, change `kind: DaemonSet`, and delete `replicas` and `strategy`.

## Example
```bash
k -n w04 get pods -l app=spread -o wide          # NODE column: where the scheduler put each replica
k -n w04 get pod <pod> -o jsonpath='{.spec.nodeName}{"\n"}'
k -n kube-system get ds                           # kube-proxy, CNI: one pod per node
```

## Check
```bash
k get ds -A -o wide      # DESIRED = number of eligible nodes
```

## Exam traps
- A Deployment with no rules can put all replicas on one node.
- A DaemonSet isn't placed on control-plane nodes unless it tolerates the control-plane taint.
- Setting `spec.nodeName` yourself skips the scheduler entirely (and taints with NoSchedule).
- The DaemonSet-from-Deployment trick: remove `replicas`, `strategy` and `status`, or the apply fails.

## Related
- kb/workloads-scheduling/podaffinity-opposite-podantiaffinity.md (one replica per node with anti-affinity)
- Lab 02-04 Q4 `spread`; Lab 02-06 static pods (pods the kubelet runs without the scheduler)

## Also asked as
- Is a Deployment node-level? Who decides which node its pods run on, and how is that different from a DaemonSet? (2026-11-28)
- deployment is node level only? (2026-11-28)
- So, if we run deployment without specifying about the node. It will create the pods on the appropriate node? (2026-11-28)
- deployment is node level or cluster level? (2026-11-28)
- In that case, we are not grantee that our 2 replicas will run on which 2 nodes. it might also run on cp and w1 and w2? (spread + control-plane toleration) (2026-11-28)
