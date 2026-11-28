---
question: "What does podAffinity do, and is it the opposite of podAntiAffinity?"
domain: workloads-scheduling
tags: podaffinity, pod affinity, podantiaffinity, pod anti-affinity, topologykey, labelselector, co-locate, spread, kubernetes.io/hostname, topology.kubernetes.io/zone
k8s: "1.37"
source: model + kb/workloads-scheduling/node-affinity-there-two-three-types-required-preferred-differ.md (cluster was offline, not re-tested)
refs: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#inter-pod-affinity-and-anti-affinity
created: 2026-11-28
updated: 2026-11-28
last_asked: 2026-11-28
times_asked: 5
---

# What does podAffinity do, and is it the opposite of podAntiAffinity?

## Answer
Yes, it's the opposite. **podAffinity = "put me in the same place as pods with label X"**, and **podAntiAffinity = "keep me away from places that have pods with label X"**. "Place" is set by `topologyKey`: a node label, and all nodes with the same value of that label count as one place (a "topology domain").

| `spec.affinity.` | Looks at | Effect | Typical use |
|---|---|---|---|
| `nodeAffinity` | **node** labels | go to nodes with property X | SSD nodes, GPU nodes, zone east |
| `podAffinity` | labels of **other running pods** | go to the domain where those pods are | web next to its redis cache (low latency) |
| `podAntiAffinity` | labels of other running pods | avoid the domain where those pods are | spread replicas: one per node / per zone |

podAntiAffinity isn't really "make the pod unique on a node". It's "avoid nodes that already have pods matching the `labelSelector`". It only becomes "one replica per node" because the selector matches **its own** label (`app=spread`) and `topologyKey` is `kubernetes.io/hostname`.

`topologyKey` changes what "same place" means:
| topologyKey | "same place" = |
|---|---|
| `kubernetes.io/hostname` | same node |
| `topology.kubernetes.io/zone` | same zone (many nodes) |

### Reading the `topologyKey` description in `k explain`
"co-located is defined as running on a node whose value of the label with key topologyKey matches that of any node on which any of the selected pods is running" works out to this algorithm:
1. Find the pods that match `labelSelector` (in the namespace).
2. Look at the nodes those pods run on, and read **the value of the label named by topologyKey** on those nodes.
3. Every node with the **same value** of that label counts as "the same place" as those pods.
4. Affinity: the new pod may only go to such a node. Anti-affinity: it may only go to a node with a **different** value (or none).

Worked example. Nodes: `n1 zone=a`, `n2 zone=a`, `n3 zone=b`. A `cache` pod runs on `n1`.
| topologyKey | value on n1 | "same place" as cache | podAffinity → allowed | podAntiAffinity → allowed |
|---|---|---|---|---|
| `kubernetes.io/hostname` | `n1` | only n1 | n1 | n2, n3 |
| `zone` | `a` | n1 **and n2** | n1, n2 | n3 |

So topologyKey is the "size of the place": hostname = one node, zone = a group of nodes. The label must exist on the nodes. A node without it isn't in any place, so it never matches affinity.

### How anti-affinity ends up as "one replica per node" (lab 02-04 `spread`)
`app: spread` in `labelSelector` is a **pod** label (from the Deployment's template), **not a node label**. No node has `app=spread`. The rule doesn't pick nodes. It tells the scheduler which pods to keep away from.

The scheduler places pods **one at a time**, and checks the rule again for each one:
```
nodes: cka-cp (tolerated), cka-w1, cka-w2       topologyKey = hostname
replica 1: nodes with an app=spread pod? none        → any node OK → cka-w1
replica 2: nodes with an app=spread pod? cka-w1      → cka-w1 ✗   → cka-w2
(scale 3): nodes with an app=spread pod? w1, w2      → only cka-cp → cka-cp
(scale 4): nodes with an app=spread pod? w1, w2, cp  → none left   → Pending
```
Anti-affinity doesn't reduce `replicas`. With `replicas: 2` you get **2 pods on 2 different nodes**: the limit is one per **node**, not one in total. Only when replicas > usable nodes do the extra pods exist but stay `Pending`.

"One per node" isn't a setting. It's the result of two things: the selector matches the pod's **own** label, and topologyKey = hostname.

Both kinds have `required…` (hard) and `preferred…` (soft, with `weight` + `podAffinityTerm`). Here `required…` is a **list**, unlike nodeAffinity's object.

## How to find it in the exam
1. `k explain pod.spec.affinity`: three fields, `nodeAffinity`, `podAffinity`, `podAntiAffinity`.
2. `k explain pod.spec.affinity.podAffinity.requiredDuringSchedulingIgnoredDuringExecution`: `<[]PodAffinityTerm>` (a list). `topologyKey` is `-required-`, and `labelSelector` is the usual `matchLabels`/`matchExpressions`.
3. `k explain pod.spec.affinity.podAffinity.preferredDuringSchedulingIgnoredDuringExecution`: `weight` + `podAffinityTerm`. The term is one level deeper than in nodeAffinity's `preference`.
4. Docs: kubernetes.io → Assigning Pods to Nodes → Inter-pod affinity and anti-affinity.

## Example
```yaml
# Deployment web: run on the same node as a pod with app=cache
spec:
  template:
    spec:
      affinity:
        podAffinity:                                   # ATTRACT
          requiredDuringSchedulingIgnoredDuringExecution:  # a list
          - labelSelector:
              matchLabels:
                app: cache                             # the OTHER pod's label
            topologyKey: kubernetes.io/hostname        # "same place" = same node
        podAntiAffinity:                               # REPEL (common combo)
          requiredDuringSchedulingIgnoredDuringExecution:
          - labelSelector:
              matchLabels:
                app: web                               # my own label: one web per node
            topologyKey: kubernetes.io/hostname
```
Result: each node gets at most one `web`, and only nodes that run a `cache` pod qualify.

## Check
```bash
k get pods -o wide -l 'app in (web,cache)'   # NODE column: web sits next to cache
k describe pod <pending-web> | grep -A3 Events # "didn't match pod affinity rules"
```

## Exam traps
- `labelSelector` selects **pods**, not nodes. `topologyKey` names a **node** label.
- Required podAffinity to a label that no pod has means `Pending`. One exception: if the pod matches its **own** affinity selector and no such pod exists yet, the first one is allowed, so it doesn't deadlock.
- The `labelSelector` only looks at pods in the **same namespace**, unless you set `namespaces` or `namespaceSelector`.
- `podAffinity` + its own label + hostname = "all replicas on one node", which is rarely what you want.
- Required anti-affinity with more replicas than domains: the extra replicas stay Pending.
- Rolling update + required anti-affinity + replicas = usable nodes means a **stuck rollout**. The default `maxSurge: 25%` rounds up to 1 extra pod, which has no free node and stays Pending. `maxUnavailable: 25%` of 3 rounds down to 0, so no old pod is removed to make room. Fix it with `maxSurge: 0, maxUnavailable: 1` in `spec.strategy.rollingUpdate`, or use `preferred…` anti-affinity.
- The control-plane toleration counts `cka-cp` as a usable node. Without it, only the workers count (2 in this lab), so `replicas: 3` gives 2 Running + 1 Pending.
- Pod (anti-)affinity is costly on big clusters. For even spreading, `topologySpreadConstraints` is the modern alternative.

## Related
- kb/workloads-scheduling/node-affinity-there-two-three-types-required-preferred-differ.md
- Lab 02-04 nodeSelector, node affinity, pod anti-affinity (Q4 `spread`)

## Also asked as
- What does podAffinity do, and is it the opposite of podAntiAffinity? (2026-11-28)
- nodeAffinity is about to define which pod can go to what kind of node like specified labed node. podAntiAffinity is about to make unique pod in the same nod. how about the podAffinity? opposite of podAntiAffinity? (2026-11-28)
- i don't understand this one. explain me. (k explain topologyKey description: co-located is defined as running on a node whose value of the label with key topologyKey matches ...) (2026-11-28)
- according to the config. it will go to all of the node that have the label with spread and the make sure one pod per one node? and how is it decide one node per one pod? (2026-11-28)
- in that case, there will be only one pod even though we set the replicas 2? (2026-11-28)
- then what will happen if we set replicas 3? we have only 2 nodes? (2026-11-28)
