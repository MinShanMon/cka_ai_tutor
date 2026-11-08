# Lab 02-05 · Taints, tolerations, PriorityClass (15 min)

**Goal:** dedicate a node, place one workload on it, and rank workloads by priority.
**Docs:** https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/ · https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/

## Task
The worker is in `~/.cka-tutor/session/w05-node`.

1. Taint the worker with `dedicated=gpu:NoSchedule`.
2. In `w05`, create pod `gpu-job` (busybox:1.37, `sleep 3600`) that **tolerates** the taint **and** is pinned to that worker with a nodeSelector on `kubernetes.io/hostname`.
3. Create PriorityClass `high-priority` (value `1000000`, not global default, description `business critical`) and `low-priority` (value `1000`).
4. In `w05`, create Deployment `critical` (nginx:1.30-alpine, 2 replicas) that uses `high-priority` and tolerates the **control-plane** taint.
5. Remove the `dedicated` taint again. `gpu-job` must keep running. Write `NoSchedule` or `NoExecute` to `~/cka-answers/w05-effect.txt`: which effect would have **evicted** a running pod without a toleration?
