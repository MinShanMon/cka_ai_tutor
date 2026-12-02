---
question: "What does kubectl set resources do: does it put every Deployment in the namespace under a restriction?"
domain: workloads-scheduling
tags: set-resources,kubectl-set,requests,limits,deployment,rollout,resources
k8s: "1.37"
source: model (help text read on kubectl v1.36.3; NotFound and --local tested on v1.37.2)
refs: https://kubernetes.io/docs/reference/kubectl/generated/kubectl_set/kubectl_set_resources/
created: 2026-12-02
updated: 2026-12-02
last_asked: 2026-12-02
times_asked: 3
---

# What does kubectl set resources do: does it put every Deployment in the namespace under a restriction?

## Answer
No. `kubectl set resources` is **not a policy**. It is an editing shortcut: it writes
`requests`/`limits` into the pod template of the object you name (Deployment, StatefulSet,
DaemonSet, Job, Pod with `--local`, …). It's the same as `k edit deploy app` and typing the
`resources:` block yourself. It creates no object, and future Deployments are not affected.

| | `k set resources` | LimitRange | ResourceQuota |
|---|---|---|---|
| Kind of thing | a kubectl command (one-time edit) | object in the namespace | object in the namespace |
| Affects | only the objects you name (or `-l` / `--all` right now) | every **new** container | every **new** pod (total) |
| Later Deployments | not affected | get defaults / bounds | count against the budget |

On a Deployment, changing the pod template starts a **rollout**: new ReplicaSet, new pods
with the new resources, old pods removed. Pod resources can't be changed with `set resources`
on a running pod (no pod template); recreate the pod.

## How to find it in the exam
1. `k set resources --help | grep -B1 -- '--requests='` →
   `kubectl set resources deployment nginx --limits=cpu=200m,memory=512Mi --requests=cpu=100m,memory=256Mi`.
2. Scope flags: `k set resources --help | grep -A1 -e '--all=' -e '--selector=' -e '--containers='`
   → `--all` (every object of that type in the namespace), `-l` (by label), `-c` (which
   containers; default `*` = all).
3. Verify the result with `k explain deploy.spec.template.spec.containers.resources`.

## Example
```bash
k create deploy app --image=nginx:1.30-alpine --replicas=2 -n w07
k set resources deploy app -n w07 --requests=cpu=200m,memory=128Mi --limits=cpu=400m,memory=256Mi
k -n w07 rollout status deploy app      # new ReplicaSet rolls out
```

## Check
`k -n w07 get deploy app -o jsonpath='{.spec.template.spec.containers[0].resources}'`
→ `{"limits":{"cpu":"400m","memory":"256Mi"},"requests":{"cpu":"200m","memory":"128Mi"}}`.

## The object must exist first (unless --local)
In `kubectl set resources deployment nginx ...`, `nginx` is the **name of an existing
Deployment** (not the image). If it doesn't exist:
`Error from server (NotFound): deployments.apps "nginx" not found`.
The one exception is `--local`: it edits YAML from a file or a pipe without the server, so
it works before the object exists:
```bash
k create deploy app --image=nginx:1.30-alpine -n w07 $do \
  | k set resources -f - --local --requests=cpu=200m,memory=128Mi --limits=cpu=400m,memory=256Mi -o yaml > app.yaml
```
(`-f -` reads from the pipe; `-o yaml` prints the result.) Tested on v1.37.2.

## Exam traps
- `set resources deployment nginx`: `nginx` = the Deployment's name, which must already exist.
- It is one edit, not a rule. For "every container in the namespace gets X", use a LimitRange.
- It triggers a rollout; during it, old and new pods both count against a ResourceQuota.
- Only `--limits` set → the API copies them into requests (help text says so).
- `-c` defaults to all containers; name one with `-c nginx` if the pod has sidecars.

## Related
- kb/workloads-scheduling/limitrange-cover-different-from-resourcequota.md
- kb/workloads-scheduling/purpose-resourcequota-if-requests-limits-already-set-pod.md
- Lab 02-07 resources-quota (session pack 03), Q3.

## Also asked as
- how about the set resources purpose? it is define all of the deployment or others to go under that restriction? (2026-12-02)
- so, we use the set resources after object is create. in the followinig case nginx must me created?   kubectl set resources deployment nginx --limits=cpu=200m,memory=512Mi --requests=cpu=100m,memory=256Mi (2026-12-02)
- then set resources is alternative way of direclty edit in deployment? (2026-12-02)
