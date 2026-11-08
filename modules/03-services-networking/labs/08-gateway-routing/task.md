# Lab 03-08 · Gateway API: matching, traffic split, Ingress migration (18 min)

**Goal:** use HTTPRoute features that Ingress can't express portably, and migrate an Ingress.
**Docs:** https://gateway-api.sigs.k8s.io/guides/traffic-splitting/ · https://gateway-api.sigs.k8s.io/guides/http-routing/ · https://gateway-api.sigs.k8s.io/guides/migrating-from-ingress/

## Task (namespace `n08`; Gateway `gw` already exists)
1. HTTPRoute `split`: host `split.cka.test`. Send **80%** to `app-v1` and **20%** to `app-v2`.
2. HTTPRoute `canary`: host `canary.cka.test`. Requests with header `X-Canary: true` go to `app-v2`, everything else to `app-v1`.
3. Migrate Ingress `legacy` to HTTPRoute `legacy` attached to `gw`, with the same host and paths: `/api` → app-v1, `/` → app-v2. Then **delete** the Ingress.

Test:
```bash
k -n n08 exec client -- wget -qO- --header 'Host: canary.cka.test' --header 'X-Canary: true' http://traefik.traefik.svc.cluster.local/
```
