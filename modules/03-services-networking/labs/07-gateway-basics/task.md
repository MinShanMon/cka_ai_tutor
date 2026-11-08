# Lab 03-07 · Gateway API: GatewayClass, Gateway, HTTPRoute (20 min)

**Goal:** expose apps through Gateway API, including a route from another namespace.
**Docs:** https://kubernetes.io/docs/concepts/services-networking/gateway/ · https://gateway-api.sigs.k8s.io/api-types/gateway/ · https://gateway-api.sigs.k8s.io/guides/multiple-ns/

## Task
1. Write the `controllerName` of GatewayClass `traefik` to `~/cka-answers/n07-controller.txt`.
2. In `n07`, create Gateway `web-gw` with:
   - `gatewayClassName: traefik`
   - one listener named `http`, protocol `HTTP`, **port 8000** (Traefik binds Gateway listeners to its `web` entryPoint on 8000)
   - routes allowed from namespaces with the label `gateway-access=yes`, plus `n07` itself (label `n07` too, or use a selector that matches both)
3. In `n07`, create HTTPRoute `app-route`: hostname `app.gw.cka.test`, PathPrefix `/` → Service `app:80`.
4. In `n07-team`, create HTTPRoute `store-route` attached to `n07/web-gw`: hostname `store.gw.cka.test` → Service `store:80`.
5. Both routes must show `Accepted=True` on their parent.

Test:
```bash
k -n n07 exec client -- wget -qO- --header 'Host: app.gw.cka.test' http://traefik.traefik.svc.cluster.local/
```
