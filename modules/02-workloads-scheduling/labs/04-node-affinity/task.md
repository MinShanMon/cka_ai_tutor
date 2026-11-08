# Lab 02-04 · nodeSelector, node affinity, pod anti-affinity (15 min)

**Goal:** steer pods with hard and soft rules, and spread replicas across nodes.
**Docs:** https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/

## Task (namespace `w04`)
Worker A is line 1 of `~/.cka-tutor/session/w04-nodes` and worker B is line 2. Setup printed both. They're the same node if there's only one worker.

1. Label worker A `zone=east` and worker B `disk=ssd`.
2. Pod `east-only` (nginx:1.30-alpine) must run **only** on nodes with `zone=east`. Use a **nodeSelector**.
3. Deployment `fast` (nginx:1.30-alpine, 2 replicas):
   - **required** node affinity: `disk` In (`ssd`, `nvme`)
   - **preferred** node affinity, weight 50: `zone` In (`east`)
4. Deployment `spread` (nginx:1.30-alpine, 2 replicas, label `app=spread`) must never put two replicas on the same node. Use pod anti-affinity on `kubernetes.io/hostname`. Add a toleration for the control-plane taint so both replicas can be placed even with only one worker.
