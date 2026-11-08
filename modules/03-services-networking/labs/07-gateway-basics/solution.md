# Solution 03-07

```bash
k get gatewayclass traefik -o jsonpath='{.spec.controllerName}' > ~/cka-answers/n07-controller.txt   # traefik.io/gateway-controller
k label ns n07 gateway-access=yes
```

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
metadata: {name: app-route, namespace: n07}
spec:
  parentRefs: [{name: web-gw}]
  hostnames: [app.gw.cka.test]
  rules:
  - matches: [{path: {type: PathPrefix, value: /}}]
    backendRefs: [{name: app, port: 80}]
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: store-route, namespace: n07-team}
spec:
  parentRefs: [{name: web-gw, namespace: n07}]
  hostnames: [store.gw.cka.test]
  rules: [{backendRefs: [{name: store, port: 80}]}]
```

```bash
k -n n07 get gateway web-gw                 # PROGRAMMED True
k get httproute -A                          # describe shows Accepted / ResolvedRefs
k -n n07 exec client -- wget -qO- --header 'Host: store.gw.cka.test' http://traefik.traefik.svc.cluster.local/
```

Why port 8000: with Traefik, a Gateway listener must match one of its entryPoints. Here that's `web`, inside the pod on :8000, which the `traefik` Service exposes on :80. Other controllers, like Envoy Gateway or Cilium, create a Service per Gateway, and the listener port is the public port.
