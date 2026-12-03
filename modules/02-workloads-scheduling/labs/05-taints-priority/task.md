# Lab 02-05 · Taints, tolerations, PriorityClass (15 min)

**Goal:** dedicate a node, place one workload on it, and rank workloads by priority.
**Docs:** https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/ · https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/

## Task
The worker is in `~/.cka-tutor/session/w05-node`.

1. Taint the worker with `dedicated=gpu:NoSchedule`.
2. In `w05`, create pod `gpu-job` (busybox:1.37, `sleep 3600`) that **tolerates** the taint **and** is pinned to that worker with a nodeSelector on `kubernetes.io/hostname`.
3. Create PriorityClass `high-priority` (value `1000000`, not global default, description `business critical`) and `low-priority` (value `1000`).
4. In `w05`, create Deployment `critical` (nginx:1.30-alpine, 2 replicas) that uses `high-priority` and tolerates the **control-plane** taint.
5. Watch `NoExecute` evict a running pod:
   1. Remove the `dedicated` taint from the worker.
   2. In `w05`, create pod `visitor` (busybox:1.37, `sleep 3600`), pinned to the worker with a nodeSelector on `kubernetes.io/hostname`. Give it **no** tolerations. It must be Running.
   3. `gpu-job` must survive the next step. Without recreating it, add a toleration for `dedicated=gpu:NoExecute` to the running `gpu-job` (keep its NoSchedule toleration).
   4. Taint the worker with `dedicated=gpu:NoExecute` and watch the pods in `w05`. Write the name of every pod that was evicted to `~/cka-answers/w05-evicted.txt`, one name per line.
   5. Remove the `dedicated` taint again.
