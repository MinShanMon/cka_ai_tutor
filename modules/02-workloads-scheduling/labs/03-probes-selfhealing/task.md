# Lab 02-03 · Probes and self-healing (12 min)

**Goal:** choose the right probe for each job, and let Kubernetes heal the app.
**Docs:** https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/ · https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#restart-policy

## Task (namespace `w03`)
1. Deployment `web` (nginx, port 80):
   - add a **readinessProbe**: HTTP GET `/` on port 80, every 5s
   - add a **livenessProbe**: TCP socket on port 80, every 10s
2. Deployment `slow` needs about 25 seconds to start, and its liveness probe keeps killing it. **Keep the livenessProbe unchanged** and add a **startupProbe** (TCP 8080) that allows up to 60 seconds of start-up. The pod must become Running and stop restarting.
3. Create pod `once` (busybox:1.37, command `sh -c 'exit 1'`) whose failed container is retried by the kubelet, but which would **not** be restarted after a successful exit.
4. Delete one `web` pod and watch the Deployment replace it. Nothing to write down.
