---
question: "Node affinity: matchExpressions vs matchFields, do I need both or is one enough?"
domain: workloads-scheduling
tags: matchexpressions, matchfields, nodeaffinity, node affinity, nodeSelectorTerms, metadata.name, field selector, node labels
k8s: "1.37"
source: model + k explain and --dry-run=server on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#node-affinity
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 2
---

# Node affinity: matchExpressions vs matchFields, do I need both or is one enough?

## Answer
**One is enough.** Each entry in `nodeSelectorTerms` (and each `preference`) can hold `matchExpressions`, `matchFields`, or both. Use what the task needs, which is almost always **`matchExpressions` only**.

| Field | Matches on | Keys you can use | When |
|---|---|---|---|
| `matchExpressions` | node **labels** | any label key (`disk`, `zone`, `kubernetes.io/hostname`…) | 99% of tasks |
| `matchFields` | node **fields** (the object itself) | only `metadata.name` | pin to a node by its name (DaemonSets use it internally) |

Logic inside `nodeSelectorTerms`:
```
nodeSelectorTerms:          terms are ORed      (term 1 OR term 2)
- matchExpressions: [...]   inside ONE term, every requirement in
  matchFields:      [...]   matchExpressions AND matchFields is ANDed
- matchExpressions: [...]   ← a 2nd term = an alternative
```
Both use the same requirement shape: `key`, `operator` (In, NotIn, Exists, DoesNotExist, Gt, Lt), `values`.

## How to find it in the exam
1. `k explain pod.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms` gives: "The terms are ORed. A null or empty node selector term matches no objects. The requirements of them are ANDed." The fields are `matchExpressions` ("by node's labels") and `matchFields` ("by node's fields"). Neither is `-required-`.
2. Docs: kubernetes.io → Assigning Pods to Nodes → Node affinity. The examples there use only `matchExpressions`.

## Example
```yaml
nodeSelectorTerms:
- matchExpressions:              # by label (the normal way)
  - key: disk
    operator: In
    values:
    - ssd
    - nvme
```
```yaml
nodeSelectorTerms:
- matchFields:                   # by node name, the only valid key
  - key: metadata.name
    operator: In
    values:
    - cka-w2
```
The label version of pinning by name: `matchExpressions` with `key: kubernetes.io/hostname`. (On most clusters the hostname label equals the node name.)

## Check
```bash
k -n w04 get pods -l app=fast -o wide     # NODE shows where the rule sent them
```
Tested on v1.37.2 with `--dry-run=server`:
- `matchFields` with `key: metadata.name` → accepted.
- `matchFields` with `key: metadata.labels.disk` → `Invalid value: "metadata.labels.disk": not a valid field selector key`.
- An empty term `- {}` → **accepted by the API, but matches no node**, so the pod stays Pending.

## Exam traps
- **It isn't "one node = matchFields, many nodes = matchExpressions".** The difference is *what* you match on (the node name vs labels), not *how many* nodes. `matchFields` with `values: [cka-w1, cka-w2]` matches two nodes. `matchExpressions` with `kubernetes.io/hostname In [cka-w2]`, or a label only one node has (`disk=ssd`), matches one. Both fields are lists (plural names) and both take several values.
- Labels go in `matchExpressions`. Putting `disk` in `matchFields` is rejected.
- An empty term (`- {}`, or a term with an empty list) passes validation but schedules nowhere.
- Two requirements in **one** term = AND. Two **terms** = OR. "disk=ssd OR zone=east" needs two `- matchExpressions:` entries.
- `nodeSelector` (exact labels) is a separate, simpler field. It isn't part of `nodeSelectorTerms`.

## Related
- kb/workloads-scheduling/node-affinity-there-two-three-types-required-preferred-differ.md
- Lab 02-04 nodeSelector, node affinity, pod anti-affinity (Q3 `fast`)

## Also asked as
- Node affinity: matchExpressions vs matchFields, do I need both or is one enough? (2026-11-28)
- in nodeAffinity, I saw matchExpression and matchField. One use is enough? (2026-11-28)
- so, it is more like a singular use and plural use. If we have one node specify only use matchFields. If more than one node, we use matchExpressions. (2026-11-28)
