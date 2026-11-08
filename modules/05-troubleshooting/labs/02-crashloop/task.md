# Lab 05-02 · Troubleshoot: CrashLoopBackOff (12 min)

**Goal:** use `describe`, `logs --previous` and exit reasons to find out why containers restart.
**Docs:** https://kubernetes.io/docs/tasks/debug/debug-application/determine-reason-pod-failure/ · https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/

## Task (namespace `t02`)
The Deployments `web`, `reader` and `cache` keep restarting. Fix each one so its pod is Running and Ready and has stopped restarting.

1. `web`: nginx serves on port 80. Fix the problem in the Deployment, not in nginx.
2. `reader`: the program must read `/config/app.conf`. Don't change the container command. Fix the configuration instead, so that the ConfigMap `reader-config` provides that file.
3. `cache`: the app needs up to about 80 MiB of memory. Give it a memory limit of `128Mi`.

Also write the **reason** the `cache` container was terminated, exactly as Kubernetes reports it, to `~/cka-answers/t02-cache-reason.txt`.
