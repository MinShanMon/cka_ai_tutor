# Lab 03-06 · Ingress with an Ingress controller (18 min)

**Goal:** route by host and path, and terminate TLS with an Ingress resource.
**Docs:** https://kubernetes.io/docs/concepts/services-networking/ingress/ · https://kubernetes.io/docs/concepts/services-networking/ingress/#tls

## Task (namespace `n06`)
Services `shop` and `blog` (port 80) run `whoami`, which prints the pod's hostname. The controller is Traefik, IngressClass `traefik`.

1. Ingress `hosts`: `shop.cka.test` → `shop`, and `blog.cka.test` → `blog`. Path `/`, type Prefix.
2. Ingress `paths`: host `cka.test`, path `/shop` → `shop` and `/blog` → `blog`, both Prefix.
3. TLS: create a self-signed certificate for `shop.cka.test`, store it in TLS Secret `shop-tls`, and add a `tls` section for `shop.cka.test` to Ingress `hosts`.
4. Write the IngressClass name the controller is registered under to `~/cka-answers/n06-class.txt`.

Test from inside the cluster:
```bash
k -n n06 exec client -- wget -qO- --header 'Host: shop.cka.test' http://traefik.traefik.svc.cluster.local/
k -n n06 exec curl -- curl -sk --resolve shop.cka.test:443:$(k -n traefik get svc traefik -o jsonpath='{.spec.clusterIP}') https://shop.cka.test/
```
