# Lab 03-04 · NetworkPolicy: default deny + allow (15 min)

**Goal:** lock a namespace down, then open exactly the flows you need.
**Docs:** https://kubernetes.io/docs/concepts/services-networking/network-policies/#default-policies

## Task (namespace `n04`)
Pods: `web` (app=web, :80), `api` (app=api, :8080), and the clients `frontend` (role=frontend) and `other` (role=other). In namespace `n04-ext` there's pod `outsider` (role=frontend).

1. `default-deny-ingress`: deny **all ingress** to every pod in `n04`.
2. `allow-frontend-web`: allow pods with `role=frontend` **in n04** to reach `app=web` on TCP 80.
3. `allow-api-internal`: allow **any pod in n04** to reach `app=api` on TCP 8080. Pods in other namespaces stay blocked.

Expected result:

| From | → web:80 | → api:8080 |
|---|---|---|
| n04/frontend | ✅ | ✅ |
| n04/other | ❌ | ✅ |
| n04-ext/outsider | ❌ | ❌ |

Test with `kubectl -n n04 exec frontend -- wget -qO- -T2 http://web` and similar commands.
