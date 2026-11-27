# shellcheck shell=bash
# Mock task types: Services & Networking.
_ah() { kubectl -n "$1" run "$2" --image="$IMG_AGNHOST" --labels="$3" --port="$4" -- netexec --http-port="$4" >/dev/null; }
_ahwait() { kubectl -n "$1" wait --for=condition=Ready pod --all --timeout=90s >/dev/null; }
_conn() { kubectl -n "$1" exec "$2" -- /agnhost connect "$3" --timeout=3s >/dev/null 2>&1; }
_noconn() { ! _conn "$@"; }

mt_svc_q() { cat <<Q
In namespace \`$1\`, Deployment \`web\` (port 80) exists. Create ClusterIP Service \`web-svc\` (port 80 → 80) and NodePort Service \`web-np\` (port 80 → 80, nodePort **$2**).
Q
}
mt_svc_setup() { reset_ns "$1"; kubectl -n "$1" create deploy web --image="$IMG_NGINX" --replicas=2 >/dev/null; ensure_client "$1"; }
mt_svc_verify() {
  check_eq "web-svc ClusterIP 80->80" "$(kj -n "$1" svc web-svc '{.spec.type}/{.spec.ports[0].port}/{.spec.ports[0].targetPort}')" "ClusterIP/80/80"
  check_eq "web-np NodePort $2" "$(kj -n "$1" svc web-np '{.spec.type}/{.spec.ports[0].nodePort}')" "NodePort/$2"
  check_retry "web-svc serves" 20 http_ok "$1" client http://web-svc
  n=$(kj nodes '{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
  check_retry "nodePort $2 serves" 20 http_ok "$1" client "http://$n:$2"
}
mt_svc_sol() { cat <<S
\`\`\`bash
k -n $1 expose deploy web --name=web-svc --port=80
k -n $1 expose deploy web --name=web-np --type=NodePort --port=80
k -n $1 patch svc web-np --type=json -p='[{"op":"replace","path":"/spec/ports/0/nodePort","value":$2}]'
\`\`\`
S
}

mt_netpolallow_q() { cat <<Q
In namespace \`$1\`, pod \`db\` (label \`app=db\`) listens on TCP 5432. Create NetworkPolicy \`db-allow\` so that **only** pods labelled \`role=api\` in this namespace can connect to it on 5432. Pod \`other\` must be blocked.
Q
}
mt_netpolallow_setup() { "$CKA_ROOT/scripts/components/netpol-check.sh" >/dev/null; reset_ns "$1"; _ah "$1" db app=db 5432; kubectl -n "$1" expose pod db --port=5432 >/dev/null; _ah "$1" api role=api 8080; _ah "$1" other role=other 8080; _ahwait "$1"; }
mt_netpolallow_verify() {
  check_retry "api -> db:5432 allowed" 20 _conn "$1" api db:5432
  check "other -> db:5432 blocked" _noconn "$1" other db:5432
}
mt_netpolallow_sol() { cat <<S
\`\`\`yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: db-allow, namespace: $1}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress: [{from: [{podSelector: {matchLabels: {role: api}}}], ports: [{protocol: TCP, port: 5432}]}]
\`\`\`
S
}

mt_netpolns_q() { cat <<Q
In namespace \`$1\`, pod \`backend\` listens on 8080. Deny **all** ingress to pods in \`$1\` (policy \`deny-all\`). Then allow traffic to \`backend\` on 8080 **only from namespaces labelled \`team=frontend\`** (policy \`allow-frontend\`). Label namespace \`$1-front\` accordingly. Namespace \`$1-other\` must stay blocked.
Q
}
mt_netpolns_setup() {
  "$CKA_ROOT/scripts/components/netpol-check.sh" >/dev/null; reset_ns "$1" "$1-front" "$1-other"
  _ah "$1" backend app=backend 8080; kubectl -n "$1" expose pod backend --port=8080 >/dev/null
  _ah "$1-front" fe app=fe 8080; _ah "$1-other" fe app=fe 8080; _ahwait "$1"; _ahwait "$1-front"; _ahwait "$1-other"
}
mt_netpolns_verify() {
  check_eq "$1-front labelled team=frontend" "$(kj ns "$1-front" '{.metadata.labels.team}')" "frontend"
  check_eq "deny-all selects all pods for Ingress" "$(kj -n "$1" netpol deny-all '{.spec.podSelector}|{.spec.policyTypes}')" '{}|["Ingress"]'
  check_retry "$1-front -> backend allowed" 20 _conn "$1-front" fe "backend.$1:8080"
  check "$1-other -> backend blocked" _noconn "$1-other" fe "backend.$1:8080"
}
mt_netpolns_sol() { cat <<S
\`\`\`bash
k label ns $1-front team=frontend
\`\`\`
\`\`\`yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: deny-all, namespace: $1}
spec: {podSelector: {}, policyTypes: [Ingress]}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-frontend, namespace: $1}
spec:
  podSelector: {matchLabels: {app: backend}}
  policyTypes: [Ingress]
  ingress: [{from: [{namespaceSelector: {matchLabels: {team: frontend}}}], ports: [{protocol: TCP, port: 8080}]}]
\`\`\`
S
}

mt_netpolegress_q() { cat <<Q
In namespace \`$1\`, restrict **egress** from pod \`app\` (label \`app=app\`) with NetworkPolicy \`app-egress\`. Allow only DNS (UDP+TCP 53 to kube-dns in kube-system) and TCP 5432 to pod \`db\` (label \`app=db\`) in the same namespace. \`app\` → \`web:80\` must be blocked.
Q
}
mt_netpolegress_setup() {
  "$CKA_ROOT/scripts/components/netpol-check.sh" >/dev/null; reset_ns "$1"
  _ah "$1" app app=app 8080; _ah "$1" db app=db 5432; _ah "$1" web app=web 80
  kubectl -n "$1" expose pod db --port=5432 >/dev/null; kubectl -n "$1" expose pod web --port=80 >/dev/null; _ahwait "$1"
}
mt_netpolegress_verify() {
  check "policy app-egress has policyType Egress" sh -c "kubectl -n $1 get netpol app-egress -o jsonpath='{.spec.policyTypes}' | grep -q Egress"
  check_retry "app -> db:5432 (by name) allowed" 20 _conn "$1" app db:5432
  check "app -> web:80 blocked" _noconn "$1" app web:80
}
mt_netpolegress_sol() { cat <<S
\`\`\`yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: app-egress, namespace: $1}
spec:
  podSelector: {matchLabels: {app: app}}
  policyTypes: [Egress]
  egress:
  - to: [{namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}, podSelector: {matchLabels: {k8s-app: kube-dns}}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
  - to: [{podSelector: {matchLabels: {app: db}}}]
    ports: [{protocol: TCP, port: 5432}]
\`\`\`
S
}

mt_ingress_q() { cat <<Q
In namespace \`$1\`, Service \`store\` (port 80) exists. Create Ingress \`store-ing\` (IngressClass \`traefik\`) that routes host \`$2\`, path \`/\` (Prefix), to \`store:80\`.
Q
}
mt_ingress_setup() { "$CKA_ROOT/scripts/components/traefik.sh" >/dev/null; reset_ns "$1"; kubectl -n "$1" create deploy store --image="$IMG_WHOAMI" >/dev/null; kubectl -n "$1" expose deploy store --port=80 >/dev/null; ensure_client "$1"; }
mt_ingress_verify() {
  check_eq "class traefik" "$(kj -n "$1" ingress store-ing '{.spec.ingressClassName}')" "traefik"
  check_retry "Host $2 -> store" 30 sh -c "kubectl -n $1 exec client -- wget -qO- -T3 --header 'Host: $2' http://$TRAEFIK_SVC/ | grep -q 'Hostname: store-'"
}
mt_ingress_sol() { cat <<S
\`\`\`bash
k -n $1 create ingress store-ing --class=traefik --rule="$2/*=store:80"
\`\`\`
S
}

mt_ingresstls_q() { cat <<Q
In namespace \`$1\`, Services \`a\` and \`b\` exist. Create Ingress \`ab\` (class \`traefik\`) for host \`$2\`: \`/a\` → \`a:80\` and \`/b\` → \`b:80\` (Prefix). Add TLS for \`$2\` using Secret \`ab-tls\`, which you create from a self-signed certificate.
Q
}
mt_ingresstls_setup() {
  "$CKA_ROOT/scripts/components/traefik.sh" >/dev/null; reset_ns "$1"
  for x in a b; do kubectl -n "$1" create deploy $x --image="$IMG_WHOAMI" >/dev/null; kubectl -n "$1" expose deploy $x --port=80 >/dev/null; done; ensure_client "$1"
}
mt_ingresstls_verify() {
  check_retry "$2/a -> a" 30 sh -c "kubectl -n $1 exec client -- wget -qO- -T3 --header 'Host: $2' http://$TRAEFIK_SVC/a | grep -q 'Hostname: a-'"
  check "$2/b -> b" sh -c "kubectl -n $1 exec client -- wget -qO- -T3 --header 'Host: $2' http://$TRAEFIK_SVC/b | grep -q 'Hostname: b-'"
  check_eq "secret ab-tls type tls" "$(kj -n "$1" secret ab-tls '{.type}')" "kubernetes.io/tls"
  check_eq "tls section" "$(kj -n "$1" ingress ab '{.spec.tls[0].hosts[0]}/{.spec.tls[0].secretName}')" "$2/ab-tls"
}
mt_ingresstls_sol() { cat <<S
\`\`\`bash
openssl req -x509 -nodes -newkey rsa:2048 -days 30 -keyout k.pem -out c.pem -subj "/CN=$2" -addext "subjectAltName=DNS:$2"
k -n $1 create secret tls ab-tls --cert=c.pem --key=k.pem
k -n $1 create ingress ab --class=traefik --rule="$2/a*=a:80,tls=ab-tls" --rule="$2/b*=b:80"
\`\`\`
S
}

mt_gateway_q() { cat <<Q
In namespace \`$1\`, create Gateway \`gw\` (GatewayClass \`traefik\`, listener \`http\`, HTTP, port **8000**) and HTTPRoute \`app-route\` that sends host \`$2\` to Service \`app:80\`.
Q
}
mt_gateway_setup() { "$CKA_ROOT/scripts/components/traefik.sh" >/dev/null; reset_ns "$1"; kubectl -n "$1" create deploy app --image="$IMG_WHOAMI" >/dev/null; kubectl -n "$1" expose deploy app --port=80 >/dev/null; ensure_client "$1"; }
mt_gateway_verify() {
  check_eq "gateway gw class/port" "$(kj -n "$1" gateway gw '{.spec.gatewayClassName}/{.spec.listeners[0].port}')" "traefik/8000"
  check_retry "route accepted" 30 sh -c "[ \"\$(kubectl -n $1 get httproute app-route -o jsonpath='{.status.parents[0].conditions[?(@.type==\"Accepted\")].status}')\" = True ]"
  check_retry "Host $2 -> app" 30 sh -c "kubectl -n $1 exec client -- wget -qO- -T3 --header 'Host: $2' http://$TRAEFIK_SVC/ | grep -q 'Hostname: app-'"
}
mt_gateway_sol() { cat <<S
\`\`\`yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: gw, namespace: $1}
spec: {gatewayClassName: traefik, listeners: [{name: http, protocol: HTTP, port: 8000}]}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: app-route, namespace: $1}
spec: {parentRefs: [{name: gw}], hostnames: [$2], rules: [{backendRefs: [{name: app, port: 80}]}]}
\`\`\`
S
}

mt_gwsplit_q() { cat <<Q
In namespace \`$1\`, Gateway \`gw\` exists. Create HTTPRoute \`split\` for host \`$2\` that sends **70%** of traffic to Service \`v1:80\` and **30%** to Service \`v2:80\`.
Q
}
mt_gwsplit_setup() {
  "$CKA_ROOT/scripts/components/traefik.sh" >/dev/null; reset_ns "$1"
  for v in v1 v2; do kubectl -n "$1" create deploy $v --image="$IMG_WHOAMI" >/dev/null; kubectl -n "$1" expose deploy $v --port=80 >/dev/null; done
  printf 'apiVersion: gateway.networking.k8s.io/v1\nkind: Gateway\nmetadata: {name: gw}\nspec: {gatewayClassName: traefik, listeners: [{name: http, protocol: HTTP, port: 8000}]}\n' | kubectl -n "$1" apply -f - >/dev/null
  ensure_client "$1"
}
mt_gwsplit_verify() {
  check_eq "weights" "$(kj -n "$1" httproute split '{range .spec.rules[0].backendRefs[*]}{.name}={.weight} {end}')" "v1=70 v2=30 "
  check_retry "host $2 served" 30 sh -c "kubectl -n $1 exec client -- wget -qO- -T3 --header 'Host: $2' http://$TRAEFIK_SVC/ | grep -q 'Hostname: v'"
}
mt_gwsplit_sol() { cat <<S
\`\`\`yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: split, namespace: $1}
spec:
  parentRefs: [{name: gw}]
  hostnames: [$2]
  rules: [{backendRefs: [{name: v1, port: 80, weight: 70}, {name: v2, port: 80, weight: 30}]}]
\`\`\`
S
}

mt_gwcanary_q() { cat <<Q
Gateway \`gw\` in namespace \`$1\` only accepts routes from its own namespace. Change it to accept routes from **all** namespaces. In namespace \`$1-team\`, create HTTPRoute \`canary\` attached to \`$1/gw\` for host \`$2\`: requests with header \`X-Version: beta\` go to \`beta:80\`, everything else to \`stable:80\` (both Services are in \`$1-team\`).
Q
}
mt_gwcanary_setup() {
  "$CKA_ROOT/scripts/components/traefik.sh" >/dev/null; reset_ns "$1" "$1-team"
  for v in stable beta; do kubectl -n "$1-team" create deploy $v --image="$IMG_WHOAMI" >/dev/null; kubectl -n "$1-team" expose deploy $v --port=80 >/dev/null; done
  printf 'apiVersion: gateway.networking.k8s.io/v1\nkind: Gateway\nmetadata: {name: gw}\nspec: {gatewayClassName: traefik, listeners: [{name: http, protocol: HTTP, port: 8000, allowedRoutes: {namespaces: {from: Same}}}]}\n' | kubectl -n "$1" apply -f - >/dev/null
  ensure_client "$1"
}
mt_gwcanary_verify() {
  check_eq "gw allows All namespaces" "$(kj -n "$1" gateway gw '{.spec.listeners[0].allowedRoutes.namespaces.from}')" "All"
  check_retry "X-Version: beta -> beta" 30 sh -c "kubectl -n $1 exec client -- wget -qO- -T3 --header 'Host: $2' --header 'X-Version: beta' http://$TRAEFIK_SVC/ | grep -q 'Hostname: beta-'"
  check "no header -> stable" sh -c "kubectl -n $1 exec client -- wget -qO- -T3 --header 'Host: $2' http://$TRAEFIK_SVC/ | grep -q 'Hostname: stable-'"
}
mt_gwcanary_sol() { cat <<S
\`\`\`bash
k -n $1 patch gateway gw --type=json -p='[{"op":"replace","path":"/spec/listeners/0/allowedRoutes/namespaces/from","value":"All"}]'
\`\`\`
\`\`\`yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: canary, namespace: $1-team}
spec:
  parentRefs: [{name: gw, namespace: $1}]
  hostnames: [$2]
  rules:
  - matches: [{headers: [{name: X-Version, value: beta}]}]
    backendRefs: [{name: beta, port: 80}]
  - backendRefs: [{name: stable, port: 80}]
\`\`\`
S
}

mt_headless_q() { cat <<Q
In namespace \`$1\`, StatefulSet \`db\` (3 replicas, \`serviceName: db\`) has no Service yet. Create the **headless** Service \`db\` (port 80, selector \`app=db\`) so that \`db-1.db.$1.svc.cluster.local\` resolves.
Q
}
mt_headless_setup() {
  reset_ns "$1"
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: db}
spec:
  serviceName: db
  replicas: 3
  selector: {matchLabels: {app: db}}
  template:
    metadata: {labels: {app: db}}
    spec: {containers: [{name: db, image: $IMG_NGINX}]}
Y
  ensure_client "$1"
}
mt_headless_verify() {
  check_eq "svc db headless" "$(kj -n "$1" svc db '{.spec.clusterIP}/{.spec.selector.app}')" "None/db"
  check_retry "db-1.db resolves" 60 sh -c "kubectl -n $1 exec client -- nslookup db-1.db.$1.svc.cluster.local"
}
mt_headless_sol() { cat <<S
\`\`\`bash
k -n $1 create service clusterip db --clusterip=None --tcp=80:80
\`\`\`
S
}

mt_corednshosts_q() { cat <<Q
Make the name \`$2\` resolve to \`$3\` for all pods in the cluster, using the CoreDNS \`hosts\` plugin with \`fallthrough\`. Normal cluster DNS must keep working.
Q
}
mt_corednshosts_setup() {
  reset_ns "$1"; ensure_client "$1"
  kubectl -n kube-system get cm cka-tutor-mock-coredns-backup >/dev/null 2>&1 || \
    kubectl -n kube-system create cm cka-tutor-mock-coredns-backup --from-literal=Corefile="$(kj -n kube-system cm coredns '{.data.Corefile}')" >/dev/null
}
mt_corednshosts_verify() {
  check_retry "$2 -> $3" 60 sh -c "kubectl -n $1 exec client -- nslookup $2 | grep -q '$3'"
  check "kubernetes.default still resolves" sh -c "kubectl -n $1 exec client -- nslookup kubernetes.default.svc.cluster.local"
}
mt_corednshosts_reset() {
  kubectl -n kube-system get cm cka-tutor-mock-coredns-backup >/dev/null 2>&1 || return 0
  kubectl -n kube-system create cm coredns --from-literal=Corefile="$(kj -n kube-system cm cka-tutor-mock-coredns-backup '{.data.Corefile}')" --dry-run=client -o yaml | kubectl -n kube-system apply -f - >/dev/null 2>&1
  kubectl -n kube-system rollout restart deploy coredns >/dev/null 2>&1 || true
}
mt_corednshosts_sol() { cat <<S
\`\`\`bash
k -n kube-system edit cm coredns     # inside .:53 { ... } add:
#   hosts {
#      $3 $2
#      fallthrough
#   }
k -n kube-system rollout restart deploy coredns
\`\`\`
S
}
