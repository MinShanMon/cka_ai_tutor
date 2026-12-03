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
times_asked: 9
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
| "within ~2 min it must scale above 1" (see below) | nothing to type | the **result**: burner busy-loops at ~200% of its request, so the HPA raises replicas. Prove it with `k -n w08 get hpa burner -w` |

### Q1 discovery path, step by step (what each step is for)
1. **Read** `k autoscale --help | grep -B1 -- '--cpu=.*%'` for the example; `grep -A2 -- "--cpu=''"` for the flag text: `50%` = utilisation of the request; `50m`/`50` = average quantity (AverageValue).
2. **Write** the HPA YAML with the same command + `$do > file` (nothing is created yet). `grep -A4 target:` proves the % landed as `type: Utilization`, `averageUtilization: 50`.
3. **Understand** each field with explain: `hpa.spec.scaleTargetRef` → apiVersion, kind (-required-), name (-required-); `hpa.spec` → maxReplicas `<integer> -required-`, minReplicas `<integer>` (optional, default 1), metrics `<[]MetricSpec>` (a list), behavior; `hpa.spec.metrics.resource.target` → type (-required-: Utilization / Value / AverageValue) picks which of averageUtilization / averageValue / value is read.
4. **Compare** your file with the commented YAML; remove `status:`.
5. **Create** it: `k apply -f file`. 6. **Prove** it: `get hpa -w` → `<unknown>` (no metrics yet) → ~200%/50% → replicas up to 4.

## Check
Three levels, quick to deep (the short name is `hpa`, from `k api-resources | grep -i horizontal`):
1. `k -n w08 get hpa`: does it exist? REFERENCE = target, TARGETS `cpu: 201%/50%` (current/target; `<unknown>` = no metrics yet or no CPU request), MINPODS/MAXPODS, REPLICAS.
2. `k -n w08 describe hpa burner`: Conditions (`ScalingActive True ValidMetricFound`; `ScalingLimited True TooManyReplicas` = it wants more than max) and Events (`SuccessfulRescale New size: 4; reason: cpu … above target`).
3. `k -n w08 get hpa burner -o yaml`: exact spec values (what verify reads). `-w` on `get hpa` to watch it change.

`k -n w08 get hpa burner -w`: REPLICAS climbs; `k -n w08 get deploy burner` shows the same count.

### Which objects can an HPA target?
`k autoscale --help` (first lines): "Looks up a **deployment, replica set, stateful set, or replication controller** by name". Short names from `k api-resources`: `deploy`, `rs`, `sts`, `rc` (= ReplicationController, the old pre-ReplicaSet controller; it has nothing to do with HPA itself). Not a DaemonSet (`ds`): it runs one pod per node, it has no replica count to scale.

## Exam traps
- Lines printed by `--help | grep` (e.g. `kubectl autoscale rc foo --max=5 --cpu=80%`) are kubectl's own **examples to read**, not commands to run. `foo` is a placeholder name; copy the *pattern*, swap in the task's TYPE NAME and numbers.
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
- I means this respond include in your respond. So, I want you to explain. (walk through each step of the Q1 answer) (2026-12-03)
- ya why u ask me to create rc with foo name? it never ask in question? (2026-12-03)
- so, ac goes with which object? (2026-12-03)
- why you ask to create autoscale without deployment? k autoscale deploy burner -n w08 --min=1 --max=4 --cpu=50% $do > ~/cka-labs/w08/burner-hpa.yaml (2026-12-03)
- How to check the autoscale is created? (2026-12-03)
- I want to create web named hpa and deployment burner what is the cli? kubectl autoscale web deployment burner --min=2 --max=4 --cpu=50% (2026-12-03)
