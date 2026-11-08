# Lab 05-06 · Troubleshoot: quota and resource exhaustion (12 min)

**Goal:** find out why a Deployment has fewer pods than it wants, when there are no Pending pods to describe.
**Docs:** https://kubernetes.io/docs/concepts/policy/resource-quotas/ · https://kubernetes.io/docs/concepts/policy/limit-range/

## Task (namespace `t06`)
`batch` wants 5 replicas but has fewer. `report` has none at all.

1. **Don't change the ResourceQuota `compute`.**
2. Create a LimitRange named `defaults` in `t06` so containers without resources get:
   - default **request** `cpu: 100m`, `memory: 64Mi`
   - default **limit** `memory: 128Mi`

   `report` must then run with 1 ready replica.
3. Change only the CPU request of `batch` so that all **5** replicas run inside the quota. Use `150m`.
4. Write the name of the quota resource that stopped `batch` from scaling, exactly as it appears in the quota (e.g. `limits.memory`), to `~/cka-answers/t06-quota.txt`.
