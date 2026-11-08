## Hint 1
`kubectl get gatewayclass traefik -o yaml` shows `spec.controllerName`. For field help, use `kubectl explain gateway.spec.listeners.allowedRoutes`. There's no `kubectl create` for these kinds, so write YAML. The examples on gateway-api.sigs.k8s.io are allowed in the exam.

## Hint 2
- `allowedRoutes.namespaces.from` takes `Same`, `All` or `Selector`. With `Selector` you add `selector: {matchLabels: ...}`. Label `n07` too, so its own route still matches.
- A route in another namespace uses `parentRefs: [{name: web-gw, namespace: n07}]`.

## Hint 3
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: web-gw, namespace: n07}
spec:
  gatewayClassName: traefik
  listeners:
  - name: http
    protocol: HTTP
    port: 8000
    allowedRoutes:
      namespaces:
        from: Selector
        selector: {matchLabels: {gateway-access: "yes"}}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: store-route, namespace: n07-team}
spec:
  parentRefs: [{name: web-gw, namespace: n07}]
  hostnames: [store.gw.cka.test]
  rules: [{backendRefs: [{name: store, port: 80}]}]
```
Plus `kubectl label ns n07 gateway-access=yes`, and an `app-route` like `store-route` in `n07`.
