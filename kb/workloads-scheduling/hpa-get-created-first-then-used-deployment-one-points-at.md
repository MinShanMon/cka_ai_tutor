---
question: "Does the HPA get created first and then used in the Deployment? Which one points at which?"
domain: workloads-scheduling
tags: hpa,autoscale,scaletargetref,deployment,replicas
k8s: "1.37"
source: model, checked on the lab cluster (kubectl v1.36, server v1.37)
refs: https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-03
times_asked: 3
---

# Does the HPA get created first and then used in the Deployment? Which one points at which?

## Answer
No. The **Deployment exists first** and knows nothing about the HPA: there is no HPA field in a Deployment.
The **HPA points at the Deployment** through `spec.scaleTargetRef` (apiVersion / kind / name), and from then on
it changes the Deployment's `spec.replicas` for you. `k autoscale deploy burner …` is just a generator for an
HPA object whose `scaleTargetRef` is `Deployment burner`.

```
Deployment burner  ◀── scaleTargetRef ──  HPA burner
  spec.replicas: 1 → 4   (written by the HPA)   reads CPU from metrics-server, compares to target
```

| Object | Knows about the other? | You edit |
|---|---|---|
| Deployment | no | image, resources (CPU **request** needed for a % target) |
| HPA | yes: `scaleTargetRef` | min, max, metrics target, behavior |

## How to find it in the exam
1. `k autoscale --help | grep -A1 Usage` →
   `kubectl autoscale (-f FILENAME | TYPE NAME | TYPE/NAME) …`: the TYPE NAME you pass is the *target*, which must exist.
2. `k explain hpa.spec.scaleTargetRef`: "points to the target resource to scale". `-required-`.
3. `k explain deploy.spec | grep -i autoscal` prints nothing: the Deployment has no link to an HPA.

## Example
```bash
k -n w08 get deploy burner                      # exists already (from setup)
k -n w08 autoscale deploy burner --min=1 --max=4 --cpu=50%    # creates HPA "burner" → points at deploy burner
k -n w08 get hpa burner -o jsonpath='{.spec.scaleTargetRef}'  # {"apiVersion":"apps/v1","kind":"Deployment","name":"burner"}
```

### Reading the help example `kubectl autoscale rc foo --max=5 --cpu=80%`
It's the same pattern, only with a different target kind:

| Part | Meaning |
|---|---|
| `rc` | the target's TYPE: short name of ReplicationController (`k api-resources`: `replicationcontrollers rc v1`), the old ancestor of ReplicaSet/Deployment. In the exam, put `deploy` here. |
| `foo` | the target's NAME: an existing rc called foo. The new HPA is also named `foo`, unless you pass `--name`. |
| `--max=5` | maxReplicas 5. This is the only required flag. |
| (no `--min`) | `--min=-1` means not set, so the server applies its default **minReplicas 1** ("between 1 and 5" in the comment). |
| `--cpu=80%` | target: 80% average CPU utilisation of the pods' request. |

Your lab's version is `k -n w08 autoscale deploy burner --min=1 --max=4 --cpu=50%`.

### Lab 02-08 Q1: which part of the task becomes which flag and YAML line
| Task words | Flag | YAML line in the HPA |
|---|---|---|
| "an HPA named `burner`" | (default: the target's name) | `metadata.name: burner` |
| "for Deployment `burner`" | `deploy burner` | `spec.scaleTargetRef` (kind Deployment, name burner) |
| "min **1**" | `--min=1` | `spec.minReplicas: 1` |
| "max **4**" | `--max=4` | `spec.maxReplicas: 4` |
| "target **50%** average CPU" | `--cpu=50%` | `spec.metrics[0].resource` name cpu, target `type: Utilization`, `averageUtilization: 50` |
| "within ~2 min it must scale above 1" | nothing to type | the **result**: burner busy-loops at ~200% of its request, so the HPA raises replicas. Prove it with `k -n w08 get hpa burner -w` |

## Check
`k -n w08 get hpa burner -w`: REPLICAS climbs; `k -n w08 get deploy burner` shows the same count.

## Exam traps
- Don't hard-set `replicas` in the Deployment afterwards and expect it to stick: the HPA overwrites it.
  On re-`apply`, a `replicas:` in your Deployment YAML fights the HPA; drop it from the manifest.
- An HPA whose target doesn't exist is created anyway; `describe hpa` shows `FailedGetScale`.
- The HPA name and the Deployment name are independent; `k autoscale` just reuses the target's name by default (`--name` to change).

## Related
- Lab 02-08 (session pack 03), Q1/Q2.

## Also asked as
- these two step means, we create autoscale first and then we use that autoscale in deployment? (2026-12-02)
- then what is this line do? kubectl autoscale rc foo --max=5 --cpu=80% (2026-12-02)
- can you explain me the respond of question 1 and question 1. Which respond is for which part of question 1? (2026-12-03)
