## Hint 1
`kubectl create ingress <name> --class=traefik --rule="host/path*=svc:port"`. The trailing `*` makes the path type Prefix. Run `kubectl get ingressclass` to see the class name.

## Hint 2
- Make the certificate with openssl: `openssl req -x509 -nodes -newkey rsa:2048 -days 30 -keyout tls.key -out tls.crt -subj "/CN=shop.cka.test" -addext "subjectAltName=DNS:shop.cka.test"`
- Then `kubectl -n n06 create secret tls shop-tls --cert=tls.crt --key=tls.key`.
- In the rule syntax, `,tls=<secret>` adds TLS.

## Hint 3
```bash
k -n n06 create ingress hosts --class=traefik --rule="shop.cka.test/*=shop:80,tls=shop-tls" --rule="blog.cka.test/*=blog:80"
k -n n06 create ingress paths --class=traefik --rule="cka.test/shop*=shop:80" --rule="cka.test/blog*=blog:80"
k get ingressclass -o name | cut -d/ -f2 > ~/cka-answers/n06-class.txt
```
