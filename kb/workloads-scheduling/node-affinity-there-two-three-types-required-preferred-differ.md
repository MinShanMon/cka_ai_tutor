---
question: "Node affinity: are there two or three types, and how do required and preferred differ?"
domain: workloads-scheduling
tags: nodeaffinity, node affinity, affinity, requiredDuringSchedulingIgnoredDuringExecution, preferredDuringSchedulingIgnoredDuringExecution, requiredDuringSchedulingRequiredDuringExecution, nodeselector, weight, matchExpressions, operator
k8s: "1.37"
source: model + k explain on the local v1.37.2 cluster
refs: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#node-affinity
created: 2026-11-27
updated: 2026-11-27
last_asked: 2026-11-28
times_asked: 2
---

# Node affinity: are there two or three types, and how do required and preferred differ?

## Answer
**Two types exist** in the API (v1.37). `k explain pod.spec.affinity.nodeAffinity` lists exactly two fields:

| Type | Kind of rule | Scheduler step | If no node matches |
|---|---|---|---|
| `requiredDuringSchedulingIgnoredDuringExecution` | **hard** ("must") | filter | pod stays `Pending` |
| `preferredDuringSchedulingIgnoredDuringExecution` | **soft** ("try to") | score: +`weight` (1–100) per matching node | pod is placed anyway |

A **third** name shows up in courses and old docs: `requiredDuringSchedulingRequiredDuringExecution`. It was only **planned** (it would evict running pods when node labels stop matching) and has never been implemented. Don't use it, because the API rejects it as an unknown field.

Reading the long name:
```
required / preferred   DuringScheduling   Ignored DuringExecution
   hard  /  soft       when picking a node   running pods are NOT evicted if labels change later
```

Another "three" you may be thinking of: `spec.affinity` has three **kinds**, and only the first is node affinity.

| `spec.affinity.` | Looks at | Effect |
|---|---|---|
| `nodeAffinity` | node labels | attract to nodes |
| `podAffinity` | labels of pods already running (per `topologyKey`) | attract to where those pods are |
| `podAntiAffinity` | same | keep away from where those pods are |

And `nodeSelector` is **not** node affinity. It's the older, simpler hard rule (exact labels, AND only, no operators, no soft version).

### How a pod gets placed (lab 02-04, Deployment `fast`)
```
nodes: cka-cp (taint), cka-w1 zone=east, cka-w2 disk=ssd
1. filter   required disk In (ssd,nvme)  → only cka-w2 survives
2. score    preferred zone In (east) +50 → cka-w1 would get +50, but it was already filtered out
3. result   both replicas on cka-w2
```
"Preferred" can never bring back a node that "required" filtered out.

### Shapes (the classic trap)
```yaml
affinity:
  nodeAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:    # ONE object
      nodeSelectorTerms:                               # list: terms are ORed
      - matchExpressions:                              # list: expressions are ANDed
        - key: disk
          operator: In                                 # In NotIn Exists DoesNotExist Gt Lt
          values: [ssd, nvme]                          # values are ORed
    preferredDuringSchedulingIgnoredDuringExecution:   # a LIST of weighted terms
    - weight: 50                                       # 1–100
      preference:                                      # no nodeSelectorTerms here
        matchExpressions:
        - key: zone
          operator: In
          values: [east]
```

## How to find it in the exam
1. `k explain pod.spec.affinity.nodeAffinity`: two fields. The types tell the shape: `<NodeSelector>` (object) vs `<[]PreferredSchedulingTerm>` (list).
2. `k explain pod.spec.affinity.nodeAffinity --recursive` prints the whole tree.
3. Operators: `k explain pod.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms.matchExpressions.operator`.
4. Docs: kubernetes.io → Concepts → Scheduling, Preemption and Eviction → Assigning Pods to Nodes → Node affinity (copy the YAML from there).

## Example
```bash
k get nodes -L zone,disk                              # see the labels the rules use
k -n w04 get pods -l app=fast -o wide                 # which node each replica got
k -n w04 describe pod <pending-pod> | grep -A3 Events # FailedScheduling: didn't match Pod's node affinity/selector
```

## Check
```bash
k -n w04 get deploy fast -o jsonpath='{.spec.template.spec.affinity.nodeAffinity}{"\n"}'
```
Both keys (`required…`, `preferred…`) appear, and all replicas run on a node that passes the required rule.

## Exam traps
- `required…` is an object, `preferred…` is a list (`- weight:`). Swapping them gives a decode error.
- `preferred` uses `preference`, not `nodeSelectorTerms`.
- `affinity` goes in the **pod** spec (`spec.template.spec` in a Deployment), next to `containers`.
- `NotIn` / `DoesNotExist` give anti-affinity behaviour for nodes. Taints are the other way to keep pods off nodes.
- Relabelling a node doesn't move running pods (IgnoredDuringExecution). Delete them to reschedule.
- `requiredDuringSchedulingRequiredDuringExecution` doesn't exist in the API.

## Related
- Lab 02-04 nodeSelector, node affinity, pod anti-affinity (Q2 nodeSelector, Q3 `fast`, Q4 `spread`)
- Lab 02-05 Taints, tolerations, PriorityClass

## Also asked as
- Node affinity: are there two or three types, and how do required and preferred differ? (2026-11-27)
- explain me nodeaffinity. there are two type or three type of nodeaffinity? (2026-11-27)
- how about the podAffinity? opposite of podAntiAffinity? (2026-11-28)
