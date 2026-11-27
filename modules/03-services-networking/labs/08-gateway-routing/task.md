# Lab 03-08 · Gateway API: matching, traffic split, Ingress migration (18 min)

**Goal:** use HTTPRoute features that Ingress can't express portably, and migrate an Ingress.
**Docs:** https://gateway-api.sigs.k8s.io/guides/traffic-splitting/ · https://gateway-api.sigs.k8s.io/guides/http-routing/ · https://gateway-api.sigs.k8s.io/guides/migrating-from-ingress/

## Task (namespace `n08`; Gateway `gw` and Services `app-v1` and `app-v2` (port 80) already exist)
1. HTTPRoute `split`: host `split.cka.test`. Send **80%** to Service `app-v1:80` and **20%** to Service `app-v2:80`.
2. HTTPRoute `canary`: host `canary.cka.test`. Requests with header `X-Canary: true` go to Service `app-v2:80`, everything else to Service `app-v1:80`.
3. Migrate Ingress `legacy` to HTTPRoute `legacy` attached to Gateway `gw`, with the same host and paths: `/api` → `app-v1:80`, `/` → `app-v2:80`. Then **delete** the Ingress.

Test:
```bash
k -n n08 exec client -- wget -qO- --header 'Host: canary.cka.test' --header 'X-Canary: true' http://traefik.traefik.svc.cluster.local/
```
