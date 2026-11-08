#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
D="$CKA_WORK/n06"
openssl req -x509 -nodes -newkey rsa:2048 -days 30 -keyout "$D/tls.key" -out "$D/tls.crt" -subj "/CN=shop.cka.test" -addext "subjectAltName=DNS:shop.cka.test" 2>/dev/null
kubectl -n n06 create secret tls shop-tls --cert="$D/tls.crt" --key="$D/tls.key" >/dev/null
kubectl -n n06 create ingress hosts --class=traefik --rule="shop.cka.test/*=shop:80,tls=shop-tls" --rule="blog.cka.test/*=blog:80" >/dev/null
kubectl -n n06 create ingress paths --class=traefik --rule="cka.test/shop*=shop:80" --rule="cka.test/blog*=blog:80" >/dev/null
echo traefik > "$CKA_ANS/n06-class.txt"
