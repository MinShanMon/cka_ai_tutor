# shellcheck shell=bash
# Mock task types: Troubleshooting. Node-level types have _reset (score-mock.sh runs it).

mt_crashcmd_q() { cat <<Q
In namespace \`$1\`, Deployment \`shop\` is in CrashLoopBackOff. Find out why and fix it so that it serves the default nginx page on port 80. Don't change the image.
Q
}
mt_crashcmd_setup() {
  reset_ns "$1"
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: apps/v1
kind: Deployment
metadata: {name: shop}
spec:
  replicas: 1
  selector: {matchLabels: {app: shop}}
  template:
    metadata: {labels: {app: shop}}
    spec:
      containers: [{name: nginx, image: $IMG_NGINX, command: ["nginx","-g","daemon off;","-c","/etc/nginx/shop.conf"]}]
Y
}
mt_crashcmd_verify() {
  check_retry "shop ready" 60 deploy_ready "$1" shop
  check_eq "image unchanged" "$(kj -n "$1" deploy shop '{.spec.template.spec.containers[0].image}')" "nginx:1.30-alpine"
}
mt_crashcmd_sol() { cat <<S
\`kubectl -n $1 logs deploy/shop\` reports that \`/etc/nginx/shop.conf\` doesn't exist. Remove the \`command\` (the image's default command works), or point \`-c\` at \`/etc/nginx/nginx.conf\`:
\`\`\`bash
k -n $1 patch deploy shop --type=json -p='[{"op":"remove","path":"/spec/template/spec/containers/0/command"}]'
\`\`\`
S
}

mt_svcsel_q() { cat <<Q
In namespace \`$1\`, Service \`checkout\` doesn't work: \`wget http://checkout:8080\` from pod \`client\` fails. Fix the **Service** only. The Deployment is correct.
Q
}
mt_svcsel_setup() {
  reset_ns "$1"
  kubectl -n "$1" create deploy checkout --image="$IMG_AGNHOST" --replicas=2 -- /agnhost netexec --http-port=9090 >/dev/null
  kubectl -n "$1" apply -f - >/dev/null <<'Y'
apiVersion: v1
kind: Service
metadata: {name: checkout}
spec: {selector: {app: check-out}, ports: [{port: 8080, targetPort: 8080}]}
Y
  ensure_client "$1"
}
mt_svcsel_verify() {
  check_retry "client -> checkout:8080" 20 http_ok "$1" client http://checkout:8080/hostname
  check_eq "service port still 8080" "$(kj -n "$1" svc checkout '{.spec.ports[0].port}')" "8080"
}
mt_svcsel_sol() { cat <<S
There are two bugs: the selector \`app: check-out\` should be \`app: checkout\`, and \`targetPort\` should be 9090, the port the container listens on.
\`\`\`bash
k -n $1 patch svc checkout --type=merge -p '{"spec":{"selector":{"app":"checkout"}}}'
k -n $1 patch svc checkout --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":9090}]'
\`\`\`
S
}

mt_topcpu_q() { cat <<Q
Write the name of the pod in namespace \`$1\` that uses the most CPU to \`~/cka-answers/$1.txt\`.
Q
}
mt_topcpu_setup() {
  "$CKA_ROOT/scripts/components/metrics-server.sh" >/dev/null; reset_ns "$1"; rm -f "${CKA_ANS:?}/${1:?}.txt"
  for p in alpha:50m beta:300m gamma:100m; do
    kubectl -n "$1" run "${p%%:*}" --image="$IMG_BUSYBOX" --overrides="{\"spec\":{\"containers\":[{\"name\":\"c\",\"image\":\"$IMG_BUSYBOX\",\"command\":[\"sh\",\"-c\",\"while :; do :; done\"],\"resources\":{\"limits\":{\"cpu\":\"${p#*:}\"}}}]}}" >/dev/null
  done
}
mt_topcpu_verify() { check_eq "answer" "$(tr -d '[:space:]' < "$CKA_ANS/$1.txt" 2>/dev/null)" "beta"; }
mt_topcpu_sol() { cat <<S
\`\`\`bash
k top pods -n $1 --sort-by=cpu --no-headers | head -1 | awk '{print \$1}' > ~/cka-answers/$1.txt
\`\`\`
S
}

mt_metricsbroken_q() { cat <<Q
\`kubectl top\` stopped working. Fix metrics-server in \`kube-system\` (don't reinstall it). Then write the name of the pod in namespace \`$1\` that uses the most CPU to \`~/cka-answers/$1.txt\`.
Q
}
mt_metricsbroken_setup() {
  mt_topcpu_setup "$1"
  args=$(kj -n kube-system deploy metrics-server '{.spec.template.spec.containers[0].args[*]}')
  idx=0; for a in $args; do [ "$a" = "--kubelet-insecure-tls" ] && break; idx=$((idx+1)); done
  kubectl -n kube-system scale deploy metrics-server --replicas=0 >/dev/null
  if echo " $args " | grep -q ' --kubelet-insecure-tls '; then
    kubectl -n kube-system patch deploy metrics-server --type=json -p="[{\"op\":\"remove\",\"path\":\"/spec/template/spec/containers/0/args/$idx\"}]" >/dev/null
  fi
  kubectl -n kube-system scale deploy metrics-server --replicas=1 >/dev/null
}
mt_metricsbroken_verify() {
  check_retry "kubectl top nodes works" 60 kubectl top nodes
  mt_topcpu_verify "$1"
}
mt_metricsbroken_reset() { "$CKA_ROOT/scripts/components/metrics-server.sh" >/dev/null 2>&1 || true; }
mt_metricsbroken_sol() { cat <<S
\`\`\`bash
k -n kube-system logs deploy/metrics-server | tail -3     # x509: cannot validate certificate
k -n kube-system patch deploy metrics-server --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
k top pods -n $1 --sort-by=cpu --no-headers | head -1 | awk '{print \$1}' > ~/cka-answers/$1.txt
\`\`\`
S
}

mt_dnspolicy_q() { cat <<Q
In namespace \`$1\`, pod \`dnsapp\` can't resolve cluster names. Fix it so that \`nslookup api.$1.svc.cluster.local\` works inside it. Write the FQDN of Service \`api\` to \`~/cka-answers/$1.txt\`.
Q
}
mt_dnspolicy_setup() {
  reset_ns "$1"; rm -f "${CKA_ANS:?}/${1:?}.txt"
  kubectl -n "$1" create deploy api --image="$IMG_NGINX" >/dev/null; kubectl -n "$1" expose deploy api --port=80 >/dev/null
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: v1
kind: Pod
metadata: {name: dnsapp}
spec:
  dnsPolicy: None
  dnsConfig: {nameservers: [192.0.2.53]}
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"]}]
Y
}
mt_dnspolicy_verify() {
  check_retry "dnsapp resolves api.$1.svc.cluster.local" 60 sh -c "kubectl -n $1 exec dnsapp -- nslookup api.$1.svc.cluster.local"
  check_eq "FQDN file" "$(tr -d '[:space:]' < "$CKA_ANS/$1.txt" 2>/dev/null | sed 's/\.$//')" "api.$1.svc.cluster.local"
}
mt_dnspolicy_sol() { cat <<S
A pod's \`dnsPolicy\` can't be changed while it runs. Export it, set \`dnsPolicy: ClusterFirst\`, remove \`dnsConfig\`, and re-create it:
\`\`\`bash
k -n $1 get pod dnsapp -o yaml > p.yaml   # edit
k -n $1 replace --force -f p.yaml
echo api.$1.svc.cluster.local > ~/cka-answers/$1.txt
\`\`\`
S
}

mt_pullOOM_q() { cat <<Q
In namespace \`$1\`, Deployment \`worker\` never becomes ready. Its init container should use \`busybox:1.37\`, and the main container needs a memory limit of \`128Mi\`. Fix both.
Q
}
mt_pullOOM_setup() {
  reset_ns "$1"
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: apps/v1
kind: Deployment
metadata: {name: worker}
spec:
  replicas: 1
  selector: {matchLabels: {app: worker}}
  template:
    metadata: {labels: {app: worker}}
    spec:
      initContainers: [{name: init, image: "busybox:1.37-nope", command: [sh, -c, "echo init"]}]
      containers:
      - name: main
        image: $IMG_BUSYBOX
        command: ["sh","-c","x=\$(head -c 30000000 /dev/zero | tr '\\\\0' a); sleep 3600"]
        resources: {limits: {memory: 16Mi}}
Y
}
mt_pullOOM_verify() {
  check_eq "init image" "$(kj -n "$1" deploy worker '{.spec.template.spec.initContainers[0].image}')" "busybox:1.37"
  check_eq "memory limit" "$(kj -n "$1" deploy worker '{.spec.template.spec.containers[0].resources.limits.memory}')" "128Mi"
  check_retry "worker ready" 90 deploy_ready "$1" worker
}
mt_pullOOM_sol() { cat <<S
\`\`\`bash
k -n $1 set image deploy/worker init=busybox:1.37
k -n $1 set resources deploy worker -c main --limits=memory=128Mi
\`\`\`
S
}

mt_quota_q() { cat <<Q
In namespace \`$1\`, Deployment \`report\` has 0 pods and \`batch\` has fewer than its 4 replicas. **Don't change the ResourceQuota.** Give \`report\` requests \`cpu: 100m, memory: 64Mi\` and a memory limit of \`128Mi\`. Lower \`batch\`'s CPU request so that all 4 replicas fit.
Q
}
mt_quota_setup() {
  reset_ns "$1"
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: v1
kind: ResourceQuota
metadata: {name: q}
spec: {hard: {requests.cpu: 800m, requests.memory: 1Gi, limits.memory: 2Gi}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: batch}
spec:
  replicas: 4
  selector: {matchLabels: {app: batch}}
  template:
    metadata: {labels: {app: batch}}
    spec: {containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "86400"], resources: {requests: {cpu: 300m, memory: 32Mi}, limits: {memory: 64Mi}}}]}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: report}
spec:
  replicas: 1
  selector: {matchLabels: {app: report}}
  template:
    metadata: {labels: {app: report}}
    spec: {containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "86400"]}]}
Y
}
mt_quota_verify() {
  check_eq "quota unchanged" "$(kj -n "$1" quota q '{.spec.hard.requests\.cpu}')" "800m"
  check_retry "report 1/1" 90 deploy_ready "$1" report 1
  check_retry "batch 4/4" 90 deploy_ready "$1" batch 4
}
mt_quota_sol() { cat <<S
\`\`\`bash
k -n $1 describe rs -l app=report | tail -3     # must specify requests/limits
k -n $1 set resources deploy report --requests=cpu=100m,memory=64Mi --limits=memory=128Mi
k -n $1 set resources deploy batch --requests=cpu=150m,memory=32Mi    # 4x150m + 100m = 700m <= 800m
\`\`\`
S
}

mt_pending_q() { cat <<Q
In namespace \`$1\`, Deployments \`big\` and \`stateful\` are stuck in Pending. Fix \`big\` by setting its CPU request to \`100m\`. Fix \`stateful\` so that its PVC \`state\` (keep the name) binds, using an existing StorageClass.
Q
}
mt_pending_setup() {
  "$CKA_ROOT/scripts/components/local-path.sh" >/dev/null; reset_ns "$1"
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: apps/v1
kind: Deployment
metadata: {name: big}
spec:
  replicas: 1
  selector: {matchLabels: {app: big}}
  template:
    metadata: {labels: {app: big}}
    spec: {containers: [{name: c, image: $IMG_NGINX, resources: {requests: {cpu: "64"}}}]}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: state}
spec: {storageClassName: gold-ssd, accessModes: [ReadWriteOnce], resources: {requests: {storage: 100Mi}}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: stateful}
spec:
  replicas: 1
  selector: {matchLabels: {app: stateful}}
  template:
    metadata: {labels: {app: stateful}}
    spec:
      containers: [{name: c, image: $IMG_NGINX, volumeMounts: [{name: d, mountPath: /data}]}]
      volumes: [{name: d, persistentVolumeClaim: {claimName: state}}]
Y
}
mt_pending_verify() {
  check_retry "big ready" 60 deploy_ready "$1" big
  check_retry "stateful ready" 90 deploy_ready "$1" stateful
  check_eq "pvc state Bound" "$(kj -n "$1" pvc state '{.status.phase}')" "Bound"
}
mt_pending_sol() { cat <<S
\`\`\`bash
k -n $1 set resources deploy big --requests=cpu=100m
k -n $1 get pvc state -o yaml > pvc.yaml     # storageClassName: local-path; strip status/uid/resourceVersion
k -n $1 delete pvc state && k apply -f pvc.yaml
\`\`\`
S
}

mt_logs_q() { cat <<Q
In namespace \`$1\`:
1. Save the logs of the **previous** (crashed) instance of pod \`crasher\` to \`~/cka-answers/$1-prev.log\`.
2. Save only the lines containing \`ERROR\` from container \`sidecar\` of pod \`app\` to \`~/cka-answers/$1-err.log\`.
Q
}
mt_logs_setup() {
  reset_ns "$1"; rm -f "${CKA_ANS:?}/${1:?}"-*.log
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: v1
kind: Pod
metadata: {name: crasher}
spec: {containers: [{name: c, image: $IMG_BUSYBOX, command: ["sh","-c","echo 'FATAL token MOCK-$1'; sleep 2; exit 1"]}]}
---
apiVersion: v1
kind: Pod
metadata: {name: app}
spec:
  volumes: [{name: l, emptyDir: {}}]
  containers:
  - {name: main, image: $IMG_BUSYBOX, command: ["sh","-c","i=0; while true; do i=\$((i+1)); echo INFO \$i >> /l/a.log; [ \$((i%3)) -eq 0 ] && echo ERROR \$i >> /l/a.log; sleep 1; done"], volumeMounts: [{name: l, mountPath: /l}]}
  - {name: sidecar, image: $IMG_BUSYBOX, command: ["sh","-c","touch /l/a.log; tail -F /l/a.log"], volumeMounts: [{name: l, mountPath: /l}]}
Y
}
mt_logs_verify() {
  check "previous log has the FATAL token" grep -q "MOCK-$1" "$CKA_ANS/$1-prev.log"
  check "error log: ERROR lines only" sh -c "grep -q ERROR '$CKA_ANS/$1-err.log' && ! grep -v ERROR '$CKA_ANS/$1-err.log' | grep -q ."
}
mt_logs_sol() { cat <<S
\`\`\`bash
k -n $1 logs crasher --previous > ~/cka-answers/$1-prev.log
k -n $1 logs app -c sidecar | grep ERROR > ~/cka-answers/$1-err.log
\`\`\`
S
}

# ---------- node-level (destructive) ----------
mt_kubeletstopped_q() { cat <<Q
The **first worker node** (\`kubectl get nodes\`) is \`NotReady\`. Bring it back to \`Ready\`, and make sure the fix survives a reboot.
Q
}
mt_kubeletstopped_setup() { nexec "$(first_worker)" 'systemctl disable --now kubelet >/dev/null 2>&1; true'; }
mt_kubeletstopped_verify() {
  w=$(first_worker)
  check_retry "$w Ready" 60 node_ready "$w"
  check_eq "kubelet enabled" "$(nexec "$w" 'systemctl is-enabled kubelet' 2>/dev/null)" "enabled"
}
mt_kubeletstopped_reset() { nexec "$(first_worker)" 'systemctl enable --now containerd kubelet' >/dev/null 2>&1 || true; }
mt_kubeletstopped_sol() { cat <<S
\`\`\`bash
ssh <worker>; sudo -i; systemctl status kubelet; systemctl enable --now kubelet
\`\`\`
S
}

mt_kubeletconfig_q() { cat <<Q
The **first worker node** went \`NotReady\` after someone edited the kubelet configuration. Find and fix the problem.
Q
}
mt_kubeletconfig_setup() {
  nexec "$(first_worker)" "mkdir -p $BACKUP_DIR/mock; [ -f $BACKUP_DIR/mock/config.yaml ] || cp /var/lib/kubelet/config.yaml $BACKUP_DIR/mock/config.yaml; sed -i 's#^\(\s*clientCAFile:\).*#\1 /etc/kubernetes/pki/ca.pem#' /var/lib/kubelet/config.yaml; systemctl restart kubelet || true"
}
mt_kubeletconfig_verify() {
  w=$(first_worker)
  check_retry "$w Ready" 60 node_ready "$w"
  check "clientCAFile is /etc/kubernetes/pki/ca.crt" nexec "$w" "grep -q 'clientCAFile: /etc/kubernetes/pki/ca.crt' /var/lib/kubelet/config.yaml"
}
mt_kubeletconfig_reset() { nexec "$(first_worker)" "[ -f $BACKUP_DIR/mock/config.yaml ] && cp $BACKUP_DIR/mock/config.yaml /var/lib/kubelet/config.yaml && rm -f $BACKUP_DIR/mock/config.yaml; systemctl restart kubelet" >/dev/null 2>&1 || true; }
mt_kubeletconfig_sol() { cat <<S
\`\`\`bash
ssh <worker>; sudo -i; journalctl -u kubelet -e | tail     # unable to load client CA file /etc/kubernetes/pki/ca.pem
sed -i 's#ca.pem#ca.crt#' /var/lib/kubelet/config.yaml && systemctl restart kubelet
\`\`\`
S
}

mt_schedbroken_q() { cat <<Q
New pods in the cluster stay \`Pending\` without any events. Deployment \`$1/web\` must reach 2/2 ready pods. Fix the cause on the control-plane node.
Q
}
mt_schedbroken_setup() {
  reset_ns "$1"; cp=$(control_plane_node)
  nexec "$cp" "mkdir -p $BACKUP_DIR/mock; [ -f $BACKUP_DIR/mock/kube-scheduler.yaml ] || cp /etc/kubernetes/manifests/kube-scheduler.yaml $BACKUP_DIR/mock/; sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/scheduler.kubeconfig#' /etc/kubernetes/manifests/kube-scheduler.yaml"
  sleep 15; kubectl -n "$1" create deploy web --image="$IMG_NGINX" --replicas=2 >/dev/null
}
mt_schedbroken_verify() {
  check_retry "kube-scheduler Ready" 90 sh -c "[ \"\$(kubectl -n kube-system get pod kube-scheduler-$(control_plane_node) -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]"
  check_retry "$1/web 2/2" 90 deploy_ready "$1" web 2
}
mt_schedbroken_reset() { nexec "$(control_plane_node)" "[ -f $BACKUP_DIR/mock/kube-scheduler.yaml ] && cp $BACKUP_DIR/mock/kube-scheduler.yaml /etc/kubernetes/manifests/ && rm -f $BACKUP_DIR/mock/kube-scheduler.yaml" >/dev/null 2>&1 || true; }
mt_schedbroken_sol() { cat <<S
\`\`\`bash
k -n kube-system logs kube-scheduler-<cp> | tail -2      # scheduler.kubeconfig: no such file
ssh <cp>; sudo -i; sed -i 's#scheduler.kubeconfig#scheduler.conf#' /etc/kubernetes/manifests/kube-scheduler.yaml
\`\`\`
S
}

mt_apiflag_q() { cat <<Q
\`kubectl\` no longer works after a change to the kube-apiserver static pod. Fix it on the control-plane node.
Q
}
mt_apiflag_setup() {
  cp=$(control_plane_node)
  nexec "$cp" "mkdir -p $BACKUP_DIR/mock; [ -f $BACKUP_DIR/mock/kube-apiserver.yaml ] || cp /etc/kubernetes/manifests/kube-apiserver.yaml $BACKUP_DIR/mock/; sed -i 's#--service-cluster-ip-range=#--service-cluster-ip-ranges=#' /etc/kubernetes/manifests/kube-apiserver.yaml"
}
mt_apiflag_verify() {
  check_retry "API server healthy" 120 api_up
  check "manifest has --service-cluster-ip-range=" nexec "$(control_plane_node)" "grep -q -- '--service-cluster-ip-range=' /etc/kubernetes/manifests/kube-apiserver.yaml"
}
mt_apiflag_reset() {
  nexec "$(control_plane_node)" "[ -f $BACKUP_DIR/mock/kube-apiserver.yaml ] && cp $BACKUP_DIR/mock/kube-apiserver.yaml /etc/kubernetes/manifests/ && rm -f $BACKUP_DIR/mock/kube-apiserver.yaml" >/dev/null 2>&1 || true
  wait_for 180 api_up || true
}
mt_apiflag_sol() { cat <<S
\`\`\`bash
ssh <cp>; sudo -i
crictl ps -a --name kube-apiserver; crictl logs <id> 2>&1 | tail -2    # unknown flag: --service-cluster-ip-ranges
sed -i 's#--service-cluster-ip-ranges=#--service-cluster-ip-range=#' /etc/kubernetes/manifests/kube-apiserver.yaml
\`\`\`
S
}
