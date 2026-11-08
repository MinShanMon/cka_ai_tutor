# Solution 03-06

```bash
cd ~/cka-labs/n06
openssl req -x509 -nodes -newkey rsa:2048 -days 30 -keyout tls.key -out tls.crt \
  -subj "/CN=shop.cka.test" -addext "subjectAltName=DNS:shop.cka.test"
k -n n06 create secret tls shop-tls --cert=tls.crt --key=tls.key
k -n n06 create ingress hosts --class=traefik \
  --rule="shop.cka.test/*=shop:80,tls=shop-tls" --rule="blog.cka.test/*=blog:80"
k -n n06 create ingress paths --class=traefik \
  --rule="cka.test/shop*=shop:80" --rule="cka.test/blog*=blog:80"
k get ingressclass                         # traefik
echo traefik > ~/cka-answers/n06-class.txt
k -n n06 get ingress
```

What the generated `hosts` Ingress looks like:
```yaml
spec:
  ingressClassName: traefik
  tls: [{hosts: [shop.cka.test], secretName: shop-tls}]
  rules:
  - host: shop.cka.test
    http:
      paths: [{path: /, pathType: Prefix, backend: {service: {name: shop, port: {number: 80}}}}]
```

Path types:
- `Prefix` matches by path element: `/shop` matches `/shop/x` but not `/shopping`.
- `Exact` matches only that path.
- `ImplementationSpecific` behaves however the controller decides.
