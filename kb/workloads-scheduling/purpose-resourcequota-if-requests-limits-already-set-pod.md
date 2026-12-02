---
question: "What is the purpose of a ResourceQuota, if requests and limits are already set on the pod?"
domain: workloads-scheduling
tags: resourcequota,quota,namespace,requests,limits,limitrange
k8s: "1.37"
source: model (error text tested on the lab cluster, v1.37.2)
refs: https://kubernetes.io/docs/concepts/policy/resource-quotas/ · https://kubernetes.io/docs/concepts/policy/limit-range/
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-02
times_asked: 3
---

# What is the purpose of a ResourceQuota, if requests and limits are already set on the pod?

## Answer
Requests and limits are set **by the person who writes the pod** and cover **one container**.
A ResourceQuota is set **by the cluster admin** and caps the **total for the whole namespace**.
Without a quota, a team can keep adding pods (each with sensible requests) until the cluster
is full and other teams can't schedule. The quota is a budget: the API server adds up what is
already used in the namespace, and **rejects a new pod** if it would go over. The pod is never
created, so it never reaches the scheduler.

| | requests / limits | LimitRange | ResourceQuota |
|---|---|---|---|
| Who sets it | app author, in the pod | admin, per namespace | admin, per namespace |
| Scope | one container | each container, one at a time | sum of all pods in the namespace |
| Does | scheduler reserves request; kubelet enforces limit | fills defaults, enforces min/max | rejects the pod that would exceed the total |
| Can also count | – | – | object counts: `pods`, `services`, `secrets`, `persistentvolumeclaims`, … |

Analogy: requests = what each person orders; LimitRange = "max 1 dish per person, default is
soup"; ResourceQuota = the table's total budget.

## How to find it in the exam
1. `k create quota --help | grep -B1 -- '--hard='` shows `--hard=cpu=1,memory=1G,pods=2,...`:
   one flag, comma-separated `key=value`.
2. `k explain resourcequota.spec.hard`: `<map[string]Quantity>`, a map, not a list.
3. Docs: kubernetes.io → Concepts → Policies → Resource Quotas (list of valid keys).

## Example
```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: team-quota
  namespace: w07
spec:
  hard:
    requests.cpu: "2"      # sum of all pods' CPU requests ≤ 2
    requests.memory: 2Gi
    limits.cpu: "4"        # sum of all limits ≤ 4
    limits.memory: 4Gi
    pods: "10"             # at most 10 pods
```

## Check
`k -n w07 describe quota team-quota` shows `Used` vs `Hard` per key.
- **Hard** = the cap you wrote with `--hard=` (`spec.hard`). It never changes by itself.
- **Used** = what the pods in the namespace add up to right now (`status.used`), kept up to
  date by the quota controller.
- Room left = Hard − Used. A new pod is rejected if Used + its value > Hard.
```
Resource         Used   Hard
limits.cpu       1400m  4      # 1.4 of 4 CPU of limits used → 2.6 left
pods             4      10
requests.cpu     600m   2      # 2×200m + 100m + 100m → 1.4 CPU of requests left
```
Mixed units are normal: `2` = 2000m, `4Gi` = 4096Mi.

## Exam traps
- Once a quota covers `requests.*`/`limits.*`, **every** new pod must set them, or it's
  rejected: `failed quota: team-quota: must specify limits.cpu ...`. A LimitRange with
  defaults fixes this.
- Over budget → `exceeded quota: team-quota, requested: ..., used: ..., limited: ...`.
  For a Deployment the pod is never created: the error is in `k describe rs`, not on a pod.
- The quota only checks **new** pods. Pods that already exist when you create it stay.
- It counts requests/limits, not real usage (that's `k top`).
- "Used" is per row: a task asking for the used `requests.cpu` wants that one row (600m), not `limits.cpu` (1400m = 2×400m + 500m + 100m).

## Related
- Lab 02-07 resources-quota (session pack 03).
- kb/workloads-scheduling/deployment-node-level-who-decides-node-its-pods-run-that.md (scheduler uses requests).

## Also asked as
- I just create question 1 for quota. But I still don't get it what is the purpose of quota? what I understand before is resource is directly set in the pod level. (2026-12-02)
- what is the hard? (describe quota: Used / Hard columns) (2026-12-02)
- the last question confuse me. question ask used, and your answer is 600m but in describe we see used of limits and requests. why u used only requests used? (2026-12-02)
