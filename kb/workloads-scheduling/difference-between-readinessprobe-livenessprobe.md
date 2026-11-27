---
question: "What is the difference between a readinessProbe and a livenessProbe?"
domain: workloads-scheduling
tags: probe, readinessprobe, livenessprobe, startupprobe, readiness, liveness, health check, self-healing, endpoints, restart
k8s: "1.37"
source: model + checked on the local v1.37.2 cluster (k explain, --dry-run=server)
refs: https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#container-probes, https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
created: 2026-11-26
updated: 2026-11-27
last_asked: 2026-11-27
times_asked: 4
---

# What is the difference between a readinessProbe and a livenessProbe?

## Answer
Both are health checks the **kubelet** runs against a container. They differ in what happens when the check fails:

- **readinessProbe fails** → the pod is marked `Ready: False` and taken **out of the Service endpoints**. No traffic reaches it. The container is **not** restarted, and it rejoins when the probe passes again.
- **livenessProbe fails** → the kubelet **kills the container**, and then `restartPolicy` decides whether it comes back. The `RESTARTS` count goes up.

A third probe, **startupProbe**, holds off the other two until the app has started. Use it for slow starters, so liveness doesn't kill them while they boot.

| Probe | Question it answers | On failure | Shows up as |
|---|---|---|---|
| startupProbe | Has it finished starting? | container killed (after `failureThreshold × periodSeconds`) | restarts, liveness/readiness not run yet |
| livenessProbe | Is it hung, so a restart would help? | container killed and restarted | `RESTARTS` climbs, events `Liveness probe failed` |
| readinessProbe | Can it take traffic right now? | removed from Service endpoints | `READY 0/1`, pod still `Running` |

One way to remember it: liveness asks "should I **restart** you?", readiness asks "should I **send you traffic**?".

All three share one type (`Probe`), so the fields are the same:
- **handler** (pick one): `httpGet` (2xx/3xx = pass), `tcpSocket` (port opens = pass), `exec` (exit 0 = pass), `grpc`
- **timing**: `initialDelaySeconds` (0), `periodSeconds` (10), `timeoutSeconds` (1), `failureThreshold` (3), `successThreshold` (1; must be 1 for liveness and startup)

## How to find it in the exam
1. `k run --help | grep -i probe` returns nothing, because there are no probe flags. Generate the YAML (`k create deploy … --dry-run=client -o yaml`) and add the probe by hand.
2. `k explain pod.spec.containers.readinessProbe`: the DESCRIPTION line says *"Container will be removed from service endpoints if the probe fails"*. `k explain pod.spec.containers.livenessProbe` says *"Container will be restarted if the probe fails"*. That one line is the whole difference.
3. Step down for the handler fields: `k explain pod.spec.containers.livenessProbe.httpGet` (`path`, `port` is `-required-`), `… .tcpSocket`, `… .exec` (`command <[]string>`).
4. Docs page: kubernetes.io → Tasks → Configure Pods and Containers → *Configure Liveness, Readiness and Startup Probes* (copy-ready YAML). Search the docs for `liveness`.

## Example
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: probe-demo
spec:
  containers:
  - name: web
    image: nginx:1.29
    ports:
    - containerPort: 80
    readinessProbe:          # failing = no traffic, no restart
      httpGet:
        path: /              # GET http://<podIP>:80/ ; 200–399 = pass
        port: 80
      periodSeconds: 5       # check every 5s
    livenessProbe:           # failing = kubelet restarts the container
      tcpSocket:
        port: 80             # pass if the port accepts a connection
      initialDelaySeconds: 5 # wait 5s after start before the first check
      periodSeconds: 10
      failureThreshold: 3    # 3 misses in a row (≈30s) → restart
```

Slow starter (lab 02-03 task 2): keep liveness, add a startup probe. It allows `failureThreshold × periodSeconds` = 30 × 2 = 60s to start:
```yaml
    startupProbe:
      tcpSocket:
        port: 8080
      periodSeconds: 2
      failureThreshold: 30
```

### "Allow up to 60 seconds" → which numbers?
There is **no field that holds the 60**. The budget is two fields multiplied: `failureThreshold × periodSeconds` = how many failed checks are allowed × the seconds between checks.

| periodSeconds | failureThreshold | Budget | Note |
|---|---|---|---|
| 5 | 12 | 60s | checks every 5s |
| 2 | 30 | 60s | checks every 2s, so the app is detected sooner after it's up (lab solution) |
| 10 | 6 | 60s | default period; up to ~10s wasted after the app is up |
| 1 | 60 | 60s | fine, but more probe traffic |

Why not just `periodSeconds: 60`? `periodSeconds` is the **gap between checks**, not a total wait. The first check runs almost right away (`initialDelaySeconds` defaults to 0):
- `periodSeconds: 60` + default `failureThreshold: 3` → budget 3 × 60 = **180s**, not 60. And `slow` is up at ~25s, but the next check is at t=60, so it sits `0/1` for about 35s for nothing.
- `periodSeconds: 60` + `failureThreshold: 1` → budget 60s on paper, but the **first** check at t≈0 fails, and 1 failure = kill. It restarts at once and loops forever.

Any pair that multiplies to 60 is correct. A smaller `periodSeconds` just notices the app is up sooner. The budget is a **maximum**: the probe stops as soon as it passes once (≈25s for `slow`).

## Check
```bash
k get pod probe-demo                 # READY 1/1 = readiness passing; RESTARTS 0 = liveness passing
k describe pod probe-demo | grep -iE 'liveness|readiness|startup'
#   Liveness:   tcp-socket :80 delay=5s timeout=1s period=10s #success=1 #failure=3
#   Readiness:  http-get http://:80/ delay=0s timeout=1s period=5s #success=1 #failure=3
k get events --field-selector involvedObject.name=probe-demo | grep -i probe   # "Readiness probe failed" / "Liveness probe failed"
k get endpointslices -l kubernetes.io/service-name=<svc>                       # a not-ready pod drops out (or shows ready: false)
```

## Exam traps
- **Pod `Running` but `READY 0/1`** is a readiness failure, not a crash. The Service has no endpoints for it, so curl to the Service fails. Look at `describe` events, not logs first.
- **`RESTARTS` climbing with no app error in the logs** often means a bad liveness probe (wrong port or path, or too short a delay). Fix the probe, don't just raise the replicas.
- "Liveness and readiness wait for startup" is only true **if a startupProbe exists**. `k explain …startupProbe` says *"If specified, no other probes are executed until this completes"*. Without one, liveness starts at `initialDelaySeconds` (default 0) right after the container starts. In lab 02-03 `slow` (boot 25s, liveness 5s × 2 = 10s), that kills the pod before it ever opens :8080: 100+ restarts. The kubelet can't know an app is "still starting" unless you tell it with a startupProbe.
- Liveness without a startup probe on a slow app causes a **restart storm**. Add a `startupProbe` and don't loosen liveness.
- `successThreshold` must be **1** for liveness and startup. The API rejects other values: `livenessProbe.successThreshold: Invalid value: 2: must be 1` (checked with `--dry-run=server` on v1.37.2).
- Probes on a bare **Pod** can't be updated (`k explain` says *"Cannot be updated"*). Delete and recreate it, or edit the Deployment template, which rolls out new pods.
- `httpGet.port` can be a number or a named port (`name: http` under `ports`).
- A probe goes under `containers[]`, at the same level as `image`, not under `spec`.
- With `restartPolicy: Never`, one liveness failure leaves the pod `Failed` for good (see the restartPolicy entry).

## Related
- Lab 02-03 Probes and self-healing (`modules/02-workloads-scheduling/labs/03-probes-selfhealing`)
- Lab 05-02 CrashLoop troubleshooting (`modules/05-troubleshooting/labs/02-crashloop`)
- kb/workloads-scheduling/pod-yaml-have-restartpolicy-value-need.md (what happens after a liveness kill)

## Also asked as
- explain readinessProbe livenessProbe (2026-11-26)
- why question need to update starup? normally what i understand is liveness and readiness will wait startup? (2026-11-27)
- quesiton told 60s but answer is periodSeconds 5 failureThreshold 12, i confuse (2026-11-27)
- I still don't understand why can't use periodSeconds to 60? (2026-11-27)
