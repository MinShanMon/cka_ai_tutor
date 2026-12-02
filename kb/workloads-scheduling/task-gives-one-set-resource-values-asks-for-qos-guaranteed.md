---
question: "When a task gives one set of resource values and asks for QoS Guaranteed, do I set requests, limits, or both?"
domain: workloads-scheduling
tags: qos,guaranteed,burstable,besteffort,requests,limits,resources,qosclass
k8s: "1.37"
source: model (all three variants tested with --dry-run=server on v1.37.2, namespace with a LimitRange)
refs: https://kubernetes.io/docs/concepts/workloads/pods/pod-qos/
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-02
times_asked: 2
---

# When a task gives one set of resource values and asks for QoS Guaranteed, do I set requests, limits, or both?

## Answer
Set **both, to the same values**. The word "Guaranteed" is what tells you: QoS Guaranteed
means every container has requests == limits for CPU **and** memory. The task gives one set
of numbers because there is only one: request = limit = 100m / 64Mi.

This is **not** a general rule for "resources". Read the task's words:

| Task says | You set |
|---|---|
| "request cpu 100m" | `requests` only |
| "limit memory 256Mi" | `limits` only |
| "requests … and limits …" (two sets) | each as given |
| "QoS Guaranteed, using cpu X, memory Y" | `requests` **and** `limits`, both X / Y |
| "QoS Burstable" | at least one request or limit, and not all equal |
| "BestEffort" | no resources at all (and no LimitRange in the namespace) |

Tested in a namespace with a LimitRange (default limit 500m/256Mi):

| You write | Pod gets | QoS |
|---|---|---|
| requests only 100m/64Mi | limits 500m/256Mi from LimitRange | **Burstable** ✗ |
| limits only 100m/64Mi | requests copied from limits | Guaranteed |
| both 100m/64Mi | as written | Guaranteed ✓ |

## Which class you get, and what it's for
The cluster computes `status.qosClass` when the pod is created; you never set it yourself.
```
every container: cpu AND memory request == limit ──yes──▶ Guaranteed
        │ no
any request or limit set anywhere? ──yes──▶ Burstable
        │ no
        ▼
    BestEffort
```
It decides who the kubelet evicts first when a node runs out of memory:
BestEffort first → then Burstable (most over its request first) → Guaranteed last.

## How to find it in the exam
1. `k explain pod.status.qosClass`: ENUM `BestEffort`, `Burstable`, `Guaranteed`.
2. `k explain pod.spec.containers.resources`: "If Requests is omitted … it defaults to Limits
   if that is explicitly specified". That's why limits-only also works.
3. Docs: kubernetes.io → Concepts → Workloads → Pods → Pod Quality of Service Classes.

## Example
```yaml
    resources:
      requests:
        cpu: 100m
        memory: 64Mi
      limits:          # same values → Guaranteed
        cpu: 100m
        memory: 64Mi
```

## Check
`k -n w07 get pod guaranteed -o jsonpath='{.status.qosClass}'` → `Guaranteed`.

## Exam traps
- Requests only → a LimitRange (or nothing) fills limits differently → Burstable.
- Both CPU and memory must match; one matching isn't enough.
- Every container in the pod must match (init containers too), not just the first.
- Pod resources can't be changed after creation: delete and recreate.

## Related
- kb/workloads-scheduling/limitrange-cover-different-from-resourcequota.md
- Lab 02-07 resources-quota (session pack 03), Q5.

## Also asked as
- i confuse for question 5. it never tell request or limit and in your answer applied for both? so, in cka exam ask resources. then we apply for both limit and request for the same value? (2026-12-02)
- so, if the value of limit and request are the same   qosClass: will reflected as Guaranteed? if not the same what will appear? (2026-12-02)
