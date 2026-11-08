# 03 · Services & Networking (20%)

| Competency | Labs |
|---|---|
| Connectivity between Pods | 01 (pod IP vs Service) · 04/05 (policies) |
| Define and enforce Network Policies | 04 default deny + allow · 05 namespace selectors, egress, AND vs OR |
| ClusterIP, NodePort, LoadBalancer services and endpoints | 01 Service types · 02 headless + EndpointSlices |
| Gateway API to manage Ingress traffic | 07 GatewayClass/Gateway/HTTPRoute · 08 weights, headers, Ingress migration |
| Ingress controllers and Ingress resources | 06 Ingress (host, path, TLS) with Traefik |
| CoreDNS | 03 Corefile `hosts` and `rewrite`, pod DNS names |

> Ingress-NGINX was retired in March 2026. These labs use **Traefik** for both the Ingress controller (IngressClass `traefik`) and the Gateway API controller (GatewayClass `traefik`). The YAML you write is plain Kubernetes `networking.k8s.io/v1` and `gateway.networking.k8s.io/v1`. Only `ingressClassName` and `gatewayClassName` name the controller.

## How traffic reaches a pod

```mermaid
flowchart LR
  C[client] -->|NodePort :30000-32767| N[any node]
  C -->|LoadBalancer IP<br/>needs cloud/MetalLB| LB[(LB)] --> N
  N -->|kube-proxy iptables/nftables| S[Service ClusterIP]
  S -->|EndpointSlice: Ready pod IPs| P1[pod] & P2[pod]
  I[Ingress / Gateway controller] --> S
  C -->|Host / path| I
```

- **ClusterIP:** a virtual IP, reachable only inside the cluster.
- **NodePort:** ClusterIP plus a port on every node.
- **LoadBalancer:** NodePort plus an external IP from a cloud or MetalLB. Without one it stays `<pending>`, as it does in these labs.
- **Headless** (`clusterIP: None`): no virtual IP. DNS returns the pod IPs directly, and StatefulSet pods get stable names (`db-0.db.ns.svc`).
- **ExternalName:** a DNS CNAME only, with no proxying.

## NetworkPolicy rules of thumb

1. A pod is isolated in a direction (ingress/egress) **only if some policy selects it for that direction**.
2. Policies are additive (a union of allows). There are no deny rules.
3. In `from`/`to`, separate list items are **OR**. `namespaceSelector` and `podSelector` **in the same item** are **AND**.
4. Once egress is restricted, allow DNS: UDP+TCP 53 to kube-dns. Otherwise every name lookup fails.
5. Use `kubernetes.io/metadata.name: <ns>` to select a namespace by name. Every namespace has this label.

```yaml
from:
- namespaceSelector: {matchLabels: {team: mon}}   # item 1 ─┐ OR
- podSelector: {matchLabels: {role: x}}           # item 2 ─┘
---
from:
- namespaceSelector: {matchLabels: {team: mon}}   # ONE item: AND
  podSelector: {matchLabels: {role: scraper}}
```

## Gateway API roles

```mermaid
flowchart LR
  GC[GatewayClass<br/>infra provider<br/>controllerName] --> GW[Gateway<br/>cluster operator<br/>listeners: port, protocol, hostname]
  GW --> R1[HTTPRoute<br/>app team<br/>hostnames, matches, backendRefs + weights]
  R1 --> S1[Service]
```

## Docs (allowed in the exam)

- Services: https://kubernetes.io/docs/concepts/services-networking/service/
- EndpointSlices: https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/
- DNS for Services and Pods: https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/
- Customizing DNS (CoreDNS): https://kubernetes.io/docs/tasks/administer-cluster/dns-custom-nameservers/
- NetworkPolicy: https://kubernetes.io/docs/concepts/services-networking/network-policies/
- Ingress: https://kubernetes.io/docs/concepts/services-networking/ingress/ · Ingress controllers: https://kubernetes.io/docs/concepts/services-networking/ingress-controllers/
- Gateway API: https://kubernetes.io/docs/concepts/services-networking/gateway/ · https://gateway-api.sigs.k8s.io/ (allowed for CKA)
- HTTPRoute reference: https://gateway-api.sigs.k8s.io/api-types/httproute/ · Migrating from Ingress: https://gateway-api.sigs.k8s.io/guides/migrating-from-ingress/
