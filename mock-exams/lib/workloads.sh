# shellcheck shell=bash
# Mock task types: Workloads & Scheduling.  Each type: _q (question md), _setup, _verify, _sol, optional _reset.

mt_rollback_q() { cat <<Q
In namespace \`$1\`, Deployment \`$2\` runs \`nginx:1.30-alpine\`. Scale it to **4** replicas, update the image to \`nginx:1.31-alpine\`, then **roll back** to the previous revision. At the end: 4 replicas running \`nginx:1.30-alpine\`.
Q
}
mt_rollback_setup() { reset_ns "$1"; kubectl -n "$1" create deploy "$2" --image="$IMG_NGINX" --replicas=2 >/dev/null; }
mt_rollback_verify() {
  check_eq "image back to nginx:1.30-alpine" "$(kj -n "$1" deploy "$2" '{.spec.template.spec.containers[0].image}')" "nginx:1.30-alpine"
  check_retry "4/4 ready" 60 deploy_ready "$1" "$2" 4
  check "revision >= 3 (update + rollback happened)" test "$(kj -n "$1" deploy "$2" '{.metadata.annotations.deployment\.kubernetes\.io/revision}')" -ge 3
}
mt_rollback_sol() { cat <<S
\`\`\`bash
k -n $1 scale deploy $2 --replicas=4
k -n $1 set image deploy/$2 nginx=nginx:1.31-alpine && k -n $1 rollout status deploy/$2
k -n $1 rollout undo deploy/$2
\`\`\`
S
}

mt_strategy_q() { cat <<Q
In namespace \`$1\`, set Deployment \`$2\`'s rolling update to \`maxSurge: 2\` and \`maxUnavailable: 0\`. Then update the image to \`nginx:1.31-alpine\` with change cause \`mock update\`, so that it shows in \`kubectl rollout history\`.
Q
}
mt_strategy_setup() { reset_ns "$1"; kubectl -n "$1" create deploy "$2" --image="$IMG_NGINX" --replicas=3 >/dev/null; }
mt_strategy_verify() {
  check_eq "maxSurge 2 / maxUnavailable 0" "$(kj -n "$1" deploy "$2" '{.spec.strategy.rollingUpdate.maxSurge}/{.spec.strategy.rollingUpdate.maxUnavailable}')" "2/0"
  check_eq "image nginx:1.31-alpine" "$(kj -n "$1" deploy "$2" '{.spec.template.spec.containers[0].image}')" "nginx:1.31-alpine"
  check "history shows 'mock update'" sh -c "kubectl -n $1 rollout history deploy/$2 | grep -q 'mock update'"
  check_retry "3/3 ready" 60 deploy_ready "$1" "$2" 3
}
mt_strategy_sol() { cat <<S
\`\`\`bash
k -n $1 patch deploy $2 -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":2,"maxUnavailable":0}}}}'
k -n $1 set image deploy/$2 nginx=nginx:1.31-alpine
k -n $1 annotate deploy/$2 kubernetes.io/change-cause="mock update" --overwrite
\`\`\`
S
}

mt_cmenv_q() { cat <<Q
In namespace \`$1\`:
- Create ConfigMap \`app-cfg\` with \`LEVEL=debug\`.
- Create Secret \`app-sec\` with \`DB_PASS=Pa55w0rd\`.
- Create pod \`cfg-pod\` (busybox:1.37, \`sleep 3600\`) with env var \`LOG_LEVEL\` from key \`LEVEL\` of ConfigMap \`app-cfg\`, and **all** keys of Secret \`app-sec\` as env vars. Also mount ConfigMap \`app-cfg\` at \`/config\`.
Q
}
mt_cmenv_setup() { reset_ns "$1"; }
mt_cmenv_verify() {
  check_eq "configmap app-cfg" "$(kj -n "$1" cm app-cfg '{.data.LEVEL}')" "debug"
  check_eq "secret app-sec" "$(kj -n "$1" secret app-sec '{.data.DB_PASS}' | base64 --decode 2>/dev/null)" "Pa55w0rd"
  check_retry "cfg-pod Ready" 60 sh -c "[ \"\$(kubectl -n $1 get pod cfg-pod -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]"
  check_eq "env LOG_LEVEL + DB_PASS" "$(kubectl -n "$1" exec cfg-pod -- sh -c 'echo $LOG_LEVEL/$DB_PASS' 2>/dev/null)" "debug/Pa55w0rd"
  check "/config/LEVEL mounted" sh -c "kubectl -n $1 exec cfg-pod -- cat /config/LEVEL | grep -q debug"
}
mt_cmenv_sol() { cat <<S
\`\`\`bash
k -n $1 create cm app-cfg --from-literal=LEVEL=debug
k -n $1 create secret generic app-sec --from-literal=DB_PASS=Pa55w0rd
k -n $1 run cfg-pod --image=busybox:1.37 \$do -- sleep 3600 > p.yaml
#  env: [{name: LOG_LEVEL, valueFrom: {configMapKeyRef: {name: app-cfg, key: LEVEL}}}]
#  envFrom: [{secretRef: {name: app-sec}}]
#  volumeMounts: [{name: c, mountPath: /config}]   volumes: [{name: c, configMap: {name: app-cfg}}]
k apply -f p.yaml
\`\`\`
S
}

mt_daemonset_q() { cat <<Q
In namespace \`$1\`, create DaemonSet \`$2\` (busybox:1.37, \`sleep 86400\`) that runs a pod on **every** node, including the control plane.
Q
}
mt_daemonset_setup() { reset_ns "$1"; }
mt_daemonset_verify() {
  n=$(kubectl get nodes --no-headers | grep -c .)
  check_eq "desired = $n nodes" "$(kj -n "$1" ds "$2" '{.status.desiredNumberScheduled}')" "$n"
  check_retry "ready on all nodes" 60 sh -c "[ \"\$(kubectl -n $1 get ds $2 -o jsonpath='{.status.numberReady}')\" = $n ]"
}
mt_daemonset_sol() { cat <<S
\`\`\`bash
k -n $1 create deploy $2 --image=busybox:1.37 \$do -- sleep 86400 > ds.yaml
# kind: DaemonSet; delete replicas/strategy/status; add under template.spec:
#   tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
k apply -f ds.yaml
\`\`\`
S
}

mt_hpa_q() { cat <<Q
In namespace \`$1\`, Deployment \`$2\` exists. Create an **autoscaling/v2** HPA \`$2\`: min $3, max $4, average CPU utilisation $5%. Give the Deployment a CPU request of \`100m\` if it has none.
Q
}
mt_hpa_setup() { "$CKA_ROOT/scripts/components/metrics-server.sh" >/dev/null; reset_ns "$1"; kubectl -n "$1" create deploy "$2" --image="$IMG_NGINX" >/dev/null; }
mt_hpa_verify() {
  check_eq "hpa min/max/cpu" "$(kj -n "$1" hpa "$2" '{.spec.minReplicas}/{.spec.maxReplicas}/{.spec.metrics[0].resource.target.averageUtilization}')" "$3/$4/$5"
  check_eq "targets deploy $2" "$(kj -n "$1" hpa "$2" '{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}')" "Deployment/$2"
  check "deployment has a cpu request" sh -c "kubectl -n $1 get deploy $2 -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}' | grep -q ."
}
mt_hpa_sol() { cat <<S
\`\`\`bash
k -n $1 set resources deploy $2 --requests=cpu=100m
k -n $1 autoscale deploy $2 --min=$3 --max=$4 --cpu-percent=$5    # creates autoscaling/v2
\`\`\`
S
}

mt_cronjob_q() { cat <<Q
In namespace \`$1\`, create CronJob \`$2\` (busybox:1.37, command \`date\`) with schedule \`$3\`. Keep **3** successful and **1** failed Job, and forbid concurrent runs. Then start it once **now**, as Job \`$2-now\`.
Q
}
mt_cronjob_setup() { reset_ns "$1"; }
mt_cronjob_verify() {
  check_eq "schedule" "$(kj -n "$1" cronjob "$2" '{.spec.schedule}')" "$3"
  check_eq "history 3/1 + Forbid" "$(kj -n "$1" cronjob "$2" '{.spec.successfulJobsHistoryLimit}/{.spec.failedJobsHistoryLimit}/{.spec.concurrencyPolicy}')" "3/1/Forbid"
  check_retry "job $2-now complete" 60 sh -c "[ \"\$(kubectl -n $1 get job $2-now -o jsonpath='{.status.succeeded}')\" = 1 ]"
}
mt_cronjob_sol() { cat <<S
\`\`\`bash
k -n $1 create cronjob $2 --image=busybox:1.37 --schedule='$3' \$do -- date > cj.yaml
# spec: successfulJobsHistoryLimit: 3, failedJobsHistoryLimit: 1, concurrencyPolicy: Forbid
k apply -f cj.yaml && k -n $1 create job $2-now --from=cronjob/$2
\`\`\`
S
}

mt_job_q() { cat <<Q
In namespace \`$1\`, create Job \`$2\` (busybox:1.37, \`sh -c 'echo ok'\`) that must succeed **$3** times, running **$4** pods in parallel, with \`backoffLimit: 3\`.
Q
}
mt_job_setup() { reset_ns "$1"; }
mt_job_verify() {
  check_eq "completions/parallelism/backoffLimit" "$(kj -n "$1" job "$2" '{.spec.completions}/{.spec.parallelism}/{.spec.backoffLimit}')" "$3/$4/3"
  check_retry "succeeded $3" 120 sh -c "[ \"\$(kubectl -n $1 get job $2 -o jsonpath='{.status.succeeded}')\" = $3 ]"
}
mt_job_sol() { cat <<S
\`\`\`bash
k -n $1 create job $2 --image=busybox:1.37 \$do -- sh -c 'echo ok' > j.yaml   # add completions: $3, parallelism: $4, backoffLimit: 3
k apply -f j.yaml
\`\`\`
S
}

mt_nodeselector_q() { cat <<Q
Label the **first worker node** (\`kubectl get nodes\`) with \`$2\`. In namespace \`$1\`, create pod \`pinned\` (nginx:1.30-alpine) that can **only** run on nodes with the label \`$2\`.
Q
}
mt_nodeselector_setup() { reset_ns "$1"; k=${2%%=*}; for n in $(kubectl get nodes -l "$k" -o name); do kubectl label "$n" "$k"- >/dev/null; done; }
mt_nodeselector_verify() {
  w=$(first_worker); k=${2%%=*}; v=${2#*=}
  check_eq "first worker labelled $2" "$(kj node "$w" "{.metadata.labels.$k}")" "$v"
  check_eq "pinned uses nodeSelector/affinity for $2" "$(kubectl -n "$1" get pod pinned -o jsonpath='{.spec}' 2>/dev/null | grep -c "$k")" "1"
  check_retry "pinned Running on $w" 60 sh -c "[ \"\$(kubectl -n $1 get pod pinned -o jsonpath='{.status.phase}/{.spec.nodeName}')\" = 'Running/$w' ]"
}
mt_nodeselector_sol() { cat <<S
\`\`\`bash
k label node <first-worker> $2
k -n $1 run pinned --image=nginx:1.30-alpine \$do > p.yaml    # add spec.nodeSelector: {${2%%=*}: ${2#*=}}
k apply -f p.yaml
\`\`\`
S
}

mt_taint_q() { cat <<Q
Taint the **first worker node** with \`$2:NoSchedule\`. In namespace \`$1\`, create pod \`tolerant\` (busybox:1.37, \`sleep 3600\`) that tolerates the taint \`$2:NoSchedule\` and is pinned to the first worker node by \`kubernetes.io/hostname\`. **Leave the taint in place.**
Q
}
mt_taint_setup() { reset_ns "$1"; kubectl taint node "$(first_worker)" "${2%%=*}"- >/dev/null 2>&1 || true; }
mt_taint_verify() {
  w=$(first_worker); k=${2%%=*}
  check "taint $2:NoSchedule on $w" sh -c "kubectl get node $w -o jsonpath='{range .spec.taints[*]}{.key}={.value}:{.effect}{\"\\n\"}{end}' | grep -qx '$2:NoSchedule'"
  check "pod tolerates it" sh -c "kubectl -n $1 get pod tolerant -o jsonpath='{.spec.tolerations[*].key}' | grep -qw $k"
  check_retry "pod Running on $w" 60 sh -c "[ \"\$(kubectl -n $1 get pod tolerant -o jsonpath='{.status.phase}/{.spec.nodeName}')\" = 'Running/$w' ]"
}
mt_taint_reset() { kubectl taint node "$(first_worker)" "${2%%=*}"- >/dev/null 2>&1 || true; }
mt_taint_sol() { cat <<S
\`\`\`bash
k taint node <w> $2:NoSchedule
# pod spec: nodeSelector: {kubernetes.io/hostname: <w>}
#           tolerations: [{key: ${2%%=*}, operator: Equal, value: ${2#*=}, effect: NoSchedule}]
\`\`\`
S
}

mt_static_q() { cat <<Q
On the **first worker node**, create static pod \`$1\` (nginx:1.30-alpine) so that the kubelet runs it by itself. It shows up in the API as \`$1-<node>\`.
Q
}
mt_static_setup() { w=$(first_worker); nexec "$w" "rm -f /etc/kubernetes/manifests/$1.yaml" >/dev/null 2>&1 || true; }
mt_static_verify() {
  w=$(first_worker)
  check "manifest in staticPodPath on $w" nexec "$w" "p=\$(awk '/staticPodPath:/{print \$2}' /var/lib/kubelet/config.yaml); test -f \$p/$1.yaml"
  check_retry "mirror pod $1-$w Running" 60 sh -c "[ \"\$(kubectl get pod $1-$w -o jsonpath='{.status.phase}')\" = Running ]"
}
mt_static_reset() { nexec "$(first_worker)" "rm -f /etc/kubernetes/manifests/$1.yaml" >/dev/null 2>&1 || true; }
mt_static_sol() { cat <<S
\`\`\`bash
k run $1 --image=nginx:1.30-alpine \$do > $1.yaml
ssh <worker>; sudo -i; grep staticPodPath /var/lib/kubelet/config.yaml
cat > /etc/kubernetes/manifests/$1.yaml    # paste
\`\`\`
S
}

mt_antiaff_q() { cat <<Q
Create PriorityClass \`$1-high\` (value 500000). In namespace \`$1\`, create Deployment \`ha\` (nginx:1.30-alpine, 2 replicas, label \`app=ha\`) that:
- uses PriorityClass \`$1-high\`
- never puts two replicas on the same node
- tolerates the control-plane taint
Q
}
mt_antiaff_setup() { reset_ns "$1"; kubectl delete priorityclass "$1-high" --ignore-not-found >/dev/null; }
mt_antiaff_verify() {
  check_eq "priorityclass value" "$(kj priorityclass "$1-high" '{.value}')" "500000"
  check_eq "pods have priority 500000" "$(kj -n "$1" pods -l app=ha '{.items[0].spec.priority}')" "500000"
  check_eq "anti-affinity on hostname" "$(kj -n "$1" deploy ha '{.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[0].topologyKey}')" "kubernetes.io/hostname"
  check_retry "2/2 ready on 2 nodes" 60 sh -c "[ \"\$(kubectl -n $1 get pods -l app=ha -o jsonpath='{.items[*].spec.nodeName}' | tr ' ' '\n' | sort -u | grep -c .)\" = 2 ]"
}
mt_antiaff_reset() { kubectl delete priorityclass "$1-high" --ignore-not-found >/dev/null 2>&1 || true; }
mt_antiaff_sol() { cat <<S
\`\`\`bash
k create priorityclass $1-high --value=500000
# deployment template.spec: priorityClassName: $1-high
#   tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
#   affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution:
#   - {labelSelector: {matchLabels: {app: ha}}, topologyKey: kubernetes.io/hostname}
\`\`\`
S
}
