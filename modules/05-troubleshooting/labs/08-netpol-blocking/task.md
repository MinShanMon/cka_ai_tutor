# Lab 05-08 · Troubleshoot: NetworkPolicy blocking traffic (12 min)

**Goal:** read NetworkPolicies like a firewall: who is selected, which direction, from where, on which port.
**Docs:** https://kubernetes.io/docs/concepts/services-networking/network-policies/

## Task (namespace `t08`)
A three-tier app runs behind a `default-deny` policy. Test the connections with agnhost:

```bash
kubectl -n t08 exec deploy/frontend -- /agnhost connect backend:8080 --timeout=3s   # must work
kubectl -n t08 exec deploy/backend  -- /agnhost connect db:6379 --timeout=3s        # must work
kubectl -n t08 exec deploy/frontend -- /agnhost connect db:6379 --timeout=3s        # must stay BLOCKED
```

Fix the **allow** policies so the first two connections work, using the Service names (DNS).

**Rules:**
- Don't delete or change `default-deny`.
- Don't add policies that allow all traffic.
- The frontend must still be unable to reach the db.
