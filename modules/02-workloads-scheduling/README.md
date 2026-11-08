# 02 · Workloads & Scheduling (15%)

| Competency | Labs |
|---|---|
| Deployments, rolling updates and rollbacks | 01 |
| ConfigMaps and Secrets | 02 |
| Workload autoscaling | 08 HPA (+ in-place pod resize) |
| Robust, self-healing deployments | 03 probes · 09 DaemonSet/Job/CronJob |
| Pod admission and scheduling (limits, node affinity, ...) | 04 affinity · 05 taints + PriorityClass · 06 static pods · 07 requests/limits, LimitRange, ResourceQuota |

## How the scheduler decides

```mermaid
flowchart LR
  P[new Pod<br/>nodeName empty] --> F{Filter}
  F -->|resources fit?<br/>taints tolerated?<br/>nodeSelector / required affinity?<br/>anti-affinity?<br/>PVC topology?| S{Score}
  S -->|preferred affinity weights<br/>spread, image locality| B[bind to best node]
  F -->|no node fits| PEN[Pending + FailedScheduling event]
  PEN -->|PriorityClass higher?| PRE[preempt lower-priority pods]
```

- `nodeName` set → the scheduler is bypassed. Static pods and DaemonSet pods are placed this way.
- **Taints repel; tolerations allow.** A toleration never *attracts* a pod. Pair it with a nodeSelector or affinity.
- `NoSchedule` affects new pods only. `NoExecute` also evicts running pods that don't tolerate it.

## Rolling update knobs

| Field | Default | Meaning |
|---|---|---|
| `maxSurge` | 25% | Extra pods allowed above `replicas` during the update |
| `maxUnavailable` | 25% | Pods that may be not-ready during the update |
| `revisionHistoryLimit` | 10 | Old ReplicaSets kept, so you can roll back |
| `minReadySeconds` | 0 | How long a pod must be Ready before it counts as available |

## Probes

| Probe | When it fails |
|---|---|
| **startup** | The container is killed once `failureThreshold × periodSeconds` runs out. The other probes wait until startup succeeds |
| **liveness** | The container is restarted |
| **readiness** | The pod is removed from Service endpoints. Nothing restarts |

## QoS classes (who is evicted first under memory pressure)

| Class | Condition | Evicted |
|---|---|---|
| BestEffort | No requests or limits | First |
| Burstable | Some requests/limits set | Second |
| Guaranteed | requests == limits for CPU and memory in every container | Last |

## Docs (allowed in the exam)

- Deployments: https://kubernetes.io/docs/concepts/workloads/controllers/deployment/
- ConfigMaps: https://kubernetes.io/docs/concepts/configuration/configmap/ · Secrets: https://kubernetes.io/docs/concepts/configuration/secret/
- Probes: https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
- Assign pods to nodes: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/
- Taints and tolerations: https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/
- Priority and preemption: https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/
- Static pods: https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/
- Resource management: https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/ · LimitRange: https://kubernetes.io/docs/concepts/policy/limit-range/ · ResourceQuota: https://kubernetes.io/docs/concepts/policy/resource-quotas/
- HPA: https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/ · walkthrough: https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale-walkthrough/
- Resize container resources in place: https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/
- DaemonSet / Job / CronJob: https://kubernetes.io/docs/concepts/workloads/controllers/daemonset/ · https://kubernetes.io/docs/concepts/workloads/controllers/job/ · https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/
