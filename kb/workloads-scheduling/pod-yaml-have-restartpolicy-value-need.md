---
question: "Why does a pod YAML have restartPolicy, and which value do I need?"
domain: workloads-scheduling
tags: restartpolicy, restart policy, pod, always, onfailure, never, job, cronjob, deployment, crashloopbackoff, kubectl run, sidecar
k8s: "1.37"
source: model + web + checked on the local v1.37.2 cluster (k explain, --dry-run=server, demo pods)
refs: https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#restart-policy, https://kubernetes.io/docs/concepts/workloads/controllers/job/#handling-pod-and-container-failures
created: 2026-11-26
updated: 2026-11-26
last_asked: 2026-11-26
times_asked: 2
---

# Why does a pod YAML have restartPolicy, and which value do I need?

## Answer
`restartPolicy` tells the **kubelet** what to do when a container in the pod exits. You don't have to write it: if you leave it out, the API server sets `Always`. `k run … $do` prints it only because kubectl fills in the default.

It exists because pods run two kinds of work:
- **long-running** (web server, `sleep 3600`): it should come back if it dies → `Always`
- **run-to-completion** (batch, migration, one-off test): it should stop once it's done → `OnFailure` or `Never`

| Value | Exit 0 (success) | Exit ≠ 0 (failure) | Typical use |
|---|---|---|---|
| `Always` (default) | restart | restart | bare pods, Deployment / ReplicaSet / StatefulSet / DaemonSet |
| `OnFailure` | stop, pod `Completed` | restart the container in the same pod | Job / CronJob that retries in place |
| `Never` | stop, pod `Completed` | stop, pod `Error` | Job (it creates a new pod per retry), one-off `k run --rm -it` test pods |

Restarts happen **in place**: same pod, same node, `RESTARTS` goes up, with back-off 10s → 20s → 40s … up to 5 min. That's what `CrashLoopBackOff` is. The kubelet restarts containers. It never moves a pod to another node; only a controller (Deployment, Job) creates a new pod.

What the API enforces (checked on v1.37.2):
- Deployment (and RS/STS/DS) template: **only `Always`** → `Unsupported value: "Never": supported values: "Always"`
- Job / CronJob template: **only `OnFailure` or `Never`** → `Required value: valid values: "OnFailure", "Never"`. `k create job` writes `Never`.

Since 1.28 there's also a **container-level** `restartPolicy`. On an init container, `restartPolicy: Always` makes it a **sidecar**: it starts before the app containers and keeps running next to them.

## In detail

### What each value does (demo on v1.37.2, each container ran `sleep 2; exit N`)
| Pod | Exit | After 45 s | Phase | RESTARTS |
|---|---|---|---|---|
| `Always` | 0 | `Completed`, restarted anyway | `Running` | 2 |
| `OnFailure` | 0 | `Completed` | `Succeeded` | 0 |
| `OnFailure` | 1 | restarting | `Running` | 3 |
| `Never` | 0 | `Completed` | `Succeeded` | 0 |
| `Never` | 1 | `Error` | `Failed` | 0 |

`Always` restarts even after **success**, so a bare pod with `Always` never reaches `Succeeded`.
The phase only becomes `Succeeded`/`Failed` when the policy says "don't restart".

### Back-off (CrashLoopBackOff)
- The delay between restarts starts at 10 s and doubles each time (10 → 20 → 40 → 80 → 160 → **300 s cap**).
- The delay resets after the container runs **10 min** without problems.
- `KubeletCrashLoopBackOffMax` (beta, on since v1.35): a node can lower the cap with `crashLoopBackOff.maxContainerRestartPeriod` (1s–300s) in the kubelet config.
- `ReduceDefaultCrashLoopBackOffDecay` (alpha since v1.33, off): 1 s start, 60 s cap.

### Who restarts what
- The **kubelet** restarts **containers** inside the same pod (same name, IP, node, volumes). RESTARTS counts this.
- The kubelet never recreates a pod or moves it to another node. A **controller** (ReplicaSet, Job) does that, as a new pod with a new name.
- A failed **liveness probe** makes the kubelet kill the container, and then `restartPolicy` decides. With `Never`, a liveness failure leaves the pod `Failed`.

### Init containers and sidecars
- Regular init containers follow the pod policy, except that they are always retried until they succeed, unless the policy is `Never`. With `Never`, one init failure fails the pod.
- `initContainers[].restartPolicy: Always` makes a **sidecar**. It ignores the pod policy, starts before the app containers and keeps running next to them.

### Container-level policy for regular containers (`ContainerRestartRules`, beta, on since v1.35)
`containers[].restartPolicy` overrides the pod value for one container. `restartPolicyRules` restarts only on given exit codes. If you set rules, you must set the container `restartPolicy` too. Rules are checked in order and the first match wins.
```yaml
spec:
  restartPolicy: Never
  containers:
  - name: c
    image: busybox:1.37
    command: [sh, -c, 'sleep 2; exit 42']
    restartPolicy: Never          # required when restartPolicyRules is set
    restartPolicyRules:
    - action: Restart             # only allowed action
      exitCodes:
        operator: In              # In | NotIn
        values: [42]
```
Demo: exit 42 → restarted (RESTARTS 2 after 45 s). Any other code → stays stopped.
`k explain pod.spec.containers.restartPolicyRules` shows it. This is niche for the CKA; know that it exists.

### Jobs: OnFailure vs Never (demo: `exit 1`, `backoffLimit: 2`)
| Job template | What happens | Result |
|---|---|---|
| `Never` | each failure → **new pod** | 3 failed pods left, `status.failed: 3`, `BackoffLimitExceeded` |
| `OnFailure` | the **same pod** restarts in place | `BackoffLimitExceeded`, and the pod is **deleted**, so its logs are gone |

- The default `backoffLimit` is 6, and retries use the same 10 s doubling back-off.
- Use `Never` when you need the failed pods' logs to debug.
- `podFailurePolicy` requires `Never`: `only "Never" is supported when podFailurePolicy is specified`.

## How to find it in the exam
1. `k run --help | grep -A1 -- '--restart='` returns
   ```
       --restart='Always':
   	The restart policy for this Pod.  Legal values [Always, OnFailure, Never].
   ```
   The default is in the quotes.
2. `k run --help | grep -B1 -- '--restart=Never'` shows the one-off example ("don't restart it if it exits").
3. `k explain pod.spec.restartPolicy` lists the `ENUM:` values and the line "Default to Always". It's a pod-level `<string>`, a sibling of `containers:`.
4. `k explain pod.spec.initContainers.restartPolicy` explains the sidecar behaviour.
5. Docs page: kubernetes.io → Concepts → Workloads → Pods → Pod Lifecycle → Container restart policy.

## Example
```bash
export do="--dry-run=client -o yaml"
k run once --image=busybox:1.37 -n w02 --restart=Never $do -- sh -c 'echo hi'   # one-off pod
k run app  --image=busybox:1.37 -n w02 $do --command -- sleep 3600              # long-running, default Always
```
```yaml
spec:
  containers:
  - name: app
    image: busybox:1.37
  restartPolicy: Always   # pod level: same indent as containers:, applies to every container
```

## Check
```bash
k -n w02 get pod app -o jsonpath='{.spec.restartPolicy}{"\n"}'
k -n w02 get pod app        # RESTARTS column; CrashLoopBackOff = Always + a container that keeps exiting
```

## Exam traps
- Leaving the field out is fine. It defaults to `Always` on a pod. In a Job you must use `Never` or `OnFailure`, and `k create job` already writes `Never`.
- `CrashLoopBackOff` is not a policy you set. It's `Always`/`OnFailure` plus a container that keeps failing. Read `k logs <pod> --previous` and `describe` (Last State, Exit Code).
- A `sleep 3600` pod with `Always` restarts after an hour anyway. That's expected, not a bug.
- You can't change `restartPolicy` on a running pod (`Forbidden: pod updates may not change fields other than …`). Delete with `--force --grace-period=0` and apply again.
- `k run --rm -it … --restart=Never` is the usual quick test pod (e.g. DNS lookups). It's deleted when you exit the shell.
- A Job with `OnFailure` deletes its pod when it hits `backoffLimit`, so `k logs` has nothing left. Use `Never` to keep the failed pods.
- `Always` + a command that finishes (`echo hi`) = CrashLoopBackOff even though exit code is 0.

## Related
- Lab 02-02 ConfigMaps and Secrets, Q3: the `app` pod crash-looping shows `Always` at work.
- Lab 02-03 Probes and self-healing (the kubelet restarting containers).
- kb/workloads-scheduling/k-run-command-vs-args.md

## Also asked as
- why we need to restart policy in yaml? (2026-11-26)
- Explain me more about restartPolicy in detail. (2026-11-26)
