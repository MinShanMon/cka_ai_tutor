#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
hit() { via_traefik n06 client "$1" "$2" | grep -q "Hostname: $3-"; }
tls() { local ip; ip=$(kj -n traefik svc traefik '{.spec.clusterIP}')
  kubectl -n n06 exec curl -- curl -sk --max-time 4 --resolve "shop.cka.test:443:$ip" https://shop.cka.test/ 2>/dev/null | grep -q 'Hostname: shop-'; }
tlscert() { local ip; ip=$(kj -n traefik svc traefik '{.spec.clusterIP}')
  kubectl -n n06 exec curl -- sh -c "curl -skv --max-time 4 --resolve shop.cka.test:443:$ip https://shop.cka.test/ 2>&1" | grep -qi 'subject:.*CN *= *shop.cka.test'; }
check_eq "ingress hosts uses class traefik" "$(kj -n n06 ingress hosts '{.spec.ingressClassName}')" "traefik"
check_eq "ingress paths uses class traefik" "$(kj -n n06 ingress paths '{.spec.ingressClassName}')" "traefik"
check_retry "Host shop.cka.test -> shop" 30 hit shop.cka.test / shop
check "Host blog.cka.test -> blog" hit blog.cka.test / blog
check "cka.test/shop -> shop" hit cka.test /shop shop
check "cka.test/blog -> blog" hit cka.test /blog blog
check_eq "secret shop-tls is type kubernetes.io/tls" "$(kj -n n06 secret shop-tls '{.type}')" "kubernetes.io/tls"
check_eq "ingress hosts: tls for shop.cka.test with shop-tls" "$(kj -n n06 ingress hosts '{.spec.tls[0].hosts[0]}/{.spec.tls[0].secretName}')" "shop.cka.test/shop-tls"
check_retry "https://shop.cka.test served via Traefik" 20 tls
check "TLS certificate presented is CN=shop.cka.test" tlscert
check_eq "n06-class.txt" "$(tr -d '[:space:]' < "$CKA_ANS/n06-class.txt" 2>/dev/null)" "traefik"
verify_done
