# Services & Networking cheatsheet

```bash
k expose deploy web --port=80 --target-port=8080 --name=web            # ClusterIP
k expose deploy web --type=NodePort --port=80 --name=web-np $do > np.yaml   # then add nodePort: 30080
k create svc nodeport web --tcp=80:8080 --node-port=30080 $do          # selector = app=web
k create svc externalname docs --external-name=kubernetes.io
k create svc clusterip db --clusterip=None --tcp=5432 $do              # headless
k get endpointslices -l kubernetes.io/service-name=web -o wide
k run tmp --rm -it --image=busybox:1.37 --restart=Never -- wget -qO- -T2 http://web.ns
k run tmp --rm -it --image=busybox:1.37 --restart=Never -- nslookup web.ns.svc.cluster.local

# Ingress
k create ingress apps --class=traefik \
  --rule="shop.cka.test/*=shop:80" --rule="blog.cka.test/*=blog:80" \
  --rule="cka.test/shop*=shop:80" --rule="shop.cka.test/*=shop:80,tls=cka-tls" $do
k create secret tls cka-tls --cert=tls.crt --key=tls.key
openssl req -x509 -nodes -newkey rsa:2048 -days 30 -keyout tls.key -out tls.crt -subj "/CN=*.cka.test" -addext "subjectAltName=DNS:*.cka.test"

# Gateway API
k get gatewayclass ; k get gateway,httproute -A
k explain httproute.spec.rules.backendRefs ; k describe gateway gw     # Listeners / Conditions
```

## NetworkPolicy skeletons
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny, namespace: NS}
spec: {podSelector: {}, policyTypes: [Ingress, Egress]}
---
# allow DNS for everything in NS
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}, podSelector: {matchLabels: {k8s-app: kube-dns}}}]
    ports: [{port: 53, protocol: UDP}, {port: 53, protocol: TCP}]
```

## HTTPRoute skeleton
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: r, namespace: NS}
spec:
  parentRefs: [{name: gw}]
  hostnames: [app.example.com]
  rules:
  - matches: [{path: {type: PathPrefix, value: /api}, headers: [{name: X-Canary, value: "true"}]}]
    backendRefs: [{name: v2, port: 80, weight: 20}, {name: v1, port: 80, weight: 80}]
```

## CoreDNS Corefile additions (kube-system/cm coredns)
```
    hosts {
       10.10.10.10 registry.cka.local
       fallthrough
    }
    rewrite name api.internal web.n03.svc.cluster.local
```
