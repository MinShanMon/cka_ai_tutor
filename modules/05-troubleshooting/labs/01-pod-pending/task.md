# Lab 05-01 · Troubleshoot: Pending pods (12 min)

**Goal:** read the scheduler's reasons and fix three different causes of `Pending`.
**Docs:** https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/ · https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/

## Task (namespace `t01`)
Pods of the Deployments `api`, `web` and `cache` never start. Make all three Deployments fully available.

1. `api`: fix the cause and keep the memory request at `64Mi`. Use a CPU request of `100m`.
2. `web`: **do not change the Deployment.** Make the cluster satisfy it by labelling one **worker** node (not the control plane).
3. `cache`: its PVC `cache-data` must be `Bound`, using a StorageClass that exists in the cluster. Keep the PVC name.

## Rules
- Do not delete the Deployments.
