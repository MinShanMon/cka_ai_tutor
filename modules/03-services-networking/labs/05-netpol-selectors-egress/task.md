# Lab 03-05 · NetworkPolicy: namespace selectors and egress (18 min)

**Goal:** select traffic by namespace AND pod, and restrict egress without breaking DNS.
**Docs:** https://kubernetes.io/docs/concepts/services-networking/network-policies/#behavior-of-to-and-from-selectors

## Setup
| Namespace | Pods (label, port) |
|---|---|
| `n05-app` | `backend` (app=backend, :8080) |
| `n05-mon` | `scraper` (role=scraper), `grafana` (role=dashboard) |
| `n05-data` | `db` (app=db, :5432) |
| `n05-other` | `web` (app=web, :80), `intruder` (role=scraper) |

## Task
1. Label namespace `n05-mon` with `team=monitoring`.
2. In `n05-app`, create `backend-ingress`: only pods with `role=scraper` **that run in namespaces labelled `team=monitoring`** may reach `backend` on 8080. `grafana` and `intruder` must be blocked.
3. In `n05-app`, create `backend-egress`. `backend` may only:
   - resolve DNS (UDP/TCP 53 to the kube-dns pods)
   - connect to `db` in `n05-data` on TCP 5432

   Anything else, e.g. `web.n05-other:80`, must be blocked.

Test with `kubectl -n n05-mon exec scraper -- /agnhost connect backend.n05-app:8080 --timeout=3s`.
