# Services & Networking quiz

1. What's the difference between `port`, `targetPort` and `nodePort`?
   <details><summary>Answer</summary>`port` is the Service's port. `targetPort` is the container port traffic is sent to. `nodePort` is the port opened on every node (30000–32767).</details>
2. Why is a LoadBalancer Service `<pending>` on a bare kubeadm cluster? Is it usable anyway?
   <details><summary>Answer</summary>Nothing provisions external IPs: there's no cloud controller and no MetalLB. Yes, it's usable: it still gets a ClusterIP and a NodePort.</details>
3. What does DNS return for a headless Service, and what names do StatefulSet pods get?
   <details><summary>Answer</summary>The A records of the Ready pod IPs. Pods get `<pod>.<svc>.<ns>.svc.cluster.local`, e.g. `db-0.db.prod.svc.cluster.local`.</details>
4. How do you list the endpoints of Service `web`?
   <details><summary>Answer</summary>`kubectl get endpointslices -l kubernetes.io/service-name=web`</details>
5. Write the FQDN of Service `api` in namespace `shop`.
   <details><summary>Answer</summary>`api.shop.svc.cluster.local`</details>
6. In a NetworkPolicy, what's the difference between two `from` items and one item with both selectors?
   <details><summary>Answer</summary>Two items are OR. One item with both selectors is AND: pods matching podSelector inside namespaces matching namespaceSelector.</details>
7. You added a default-deny egress policy and now nothing resolves. Why?
   <details><summary>Answer</summary>DNS (UDP/TCP 53 to kube-dns) is blocked. Add an egress allow for it.</details>
8. Does a NetworkPolicy affect traffic if the CNI is plain Flannel?
   <details><summary>Answer</summary>No. Enforcement is up to the CNI (Calico, Cilium, ...). The objects are accepted but nothing enforces them.</details>
9. Which Ingress field picks the controller?
   <details><summary>Answer</summary>`spec.ingressClassName`, which names an IngressClass.</details>
10. Name the three main Gateway API resources and who owns each.
    <details><summary>Answer</summary>GatewayClass belongs to the infrastructure provider, Gateway to the cluster operator, and HTTPRoute (and other routes) to app developers.</details>
11. How do you send 10% of traffic to v2 with HTTPRoute?
    <details><summary>Answer</summary>Use two `backendRefs` in one rule with `weight: 90` and `weight: 10`.</details>
12. How does an HTTPRoute attach to a Gateway in another namespace?
    <details><summary>Answer</summary>`parentRefs` with `namespace:`. The Gateway listener's `allowedRoutes.namespaces` must allow that namespace.</details>
13. Where is the CoreDNS configuration, and how do changes take effect?
    <details><summary>Answer</summary>In ConfigMap `coredns` in `kube-system` (the Corefile). The `reload` plugin picks up changes within about a minute; `kubectl -n kube-system rollout restart deploy coredns` applies them immediately.</details>
14. Which Service type is a CNAME?
    <details><summary>Answer</summary>`ExternalName`</details>
