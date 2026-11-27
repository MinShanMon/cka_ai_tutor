# shellcheck shell=bash
# Mock task types: Cluster Architecture, Installation & Configuration.

mt_rbacsa_q() { cat <<Q
In namespace \`$1\`:
- Create ServiceAccount \`deployer\`.
- Create Role \`deployer-role\` that allows \`get\`, \`list\`, \`create\`, \`update\` on \`deployments\`.
- Bind Role \`deployer-role\` to ServiceAccount \`deployer\` with RoleBinding \`deployer-rb\`.
- Write the output of \`kubectl auth can-i delete deployments -n $1 --as=system:serviceaccount:$1:deployer\` to \`~/cka-answers/$1.txt\`.
Q
}
mt_rbacsa_setup() { reset_ns "$1"; rm -f "${CKA_ANS:?}/${1:?}.txt"; }
mt_rbacsa_verify() {
  a="system:serviceaccount:$1:deployer"
  check "can create deployments" kubectl auth can-i create deployments.apps -n "$1" --as "$a"
  check "can update deployments" kubectl auth can-i update deployments.apps -n "$1" --as "$a"
  check "cannot delete deployments" sh -c "! kubectl auth can-i delete deployments.apps -n $1 --as $a"
  check_eq "rolebinding deployer-rb" "$(kj -n "$1" rolebinding deployer-rb '{.roleRef.name}/{.subjects[0].name}')" "deployer-role/deployer"
  check_eq "answer file" "$(tr -d '[:space:]' < "$CKA_ANS/$1.txt" 2>/dev/null)" "no"
}
mt_rbacsa_sol() { cat <<S
\`\`\`bash
k -n $1 create sa deployer
k -n $1 create role deployer-role --verb=get,list,create,update --resource=deployments
k -n $1 create rolebinding deployer-rb --role=deployer-role --serviceaccount=$1:deployer
k auth can-i delete deployments -n $1 --as=system:serviceaccount:$1:deployer > ~/cka-answers/$1.txt
\`\`\`
S
}

mt_crbuser_q() { cat <<Q
Create ClusterRole \`$1-pv-reader\` allowing \`get\`, \`list\`, \`watch\` on \`persistentvolumes\`, and ClusterRoleBinding \`$1-pv-reader\` granting it to **user** \`$2\`.
Q
}
mt_crbuser_setup() { kubectl delete clusterrole "$1-pv-reader" --ignore-not-found >/dev/null; kubectl delete clusterrolebinding "$1-pv-reader" --ignore-not-found >/dev/null; }
mt_crbuser_verify() {
  check "$2 can list persistentvolumes" kubectl auth can-i list persistentvolumes --as "$2"
  check "$2 can watch persistentvolumes" kubectl auth can-i watch persistentvolumes --as "$2"
  check "$2 cannot delete persistentvolumes" sh -c "! kubectl auth can-i delete persistentvolumes --as $2"
  check "$2 cannot list secrets" sh -c "! kubectl auth can-i list secrets -A --as $2"
}
mt_crbuser_sol() { cat <<S
\`\`\`bash
k create clusterrole $1-pv-reader --verb=get,list,watch --resource=persistentvolumes
k create clusterrolebinding $1-pv-reader --clusterrole=$1-pv-reader --user=$2
\`\`\`
S
}

mt_saclusterrole_q() { cat <<Q
In namespace \`$1\`, create ServiceAccount \`monitor\`. Give it read access (\`get\`, \`list\`, \`watch\`) to **nodes** through ClusterRole \`$1-node-viewer\` and ClusterRoleBinding \`$1-node-viewer\`. Make Deployment \`agent\` (it already exists) use ServiceAccount \`monitor\`.
Q
}
mt_saclusterrole_setup() {
  reset_ns "$1"; kubectl -n "$1" create deploy agent --image="$IMG_BUSYBOX" -- sleep 86400 >/dev/null
  kubectl delete clusterrole "$1-node-viewer" --ignore-not-found >/dev/null; kubectl delete clusterrolebinding "$1-node-viewer" --ignore-not-found >/dev/null
}
mt_saclusterrole_verify() {
  a="system:serviceaccount:$1:monitor"
  check "monitor can list nodes" kubectl auth can-i list nodes --as "$a"
  check "monitor cannot delete nodes" sh -c "! kubectl auth can-i delete nodes --as $a"
  check_eq "agent uses sa monitor" "$(kj -n "$1" deploy agent '{.spec.template.spec.serviceAccountName}')" "monitor"
  check_retry "agent rolled out" 60 deploy_ready "$1" agent
}
mt_saclusterrole_sol() { cat <<S
\`\`\`bash
k -n $1 create sa monitor
k create clusterrole $1-node-viewer --verb=get,list,watch --resource=nodes
k create clusterrolebinding $1-node-viewer --clusterrole=$1-node-viewer --serviceaccount=$1:monitor
k -n $1 set serviceaccount deploy agent monitor
\`\`\`
S
}

mt_csr_q() { cat <<Q
CSR \`$2\` is waiting (key and CSR are in \`~/cka-labs/$1/\`). Approve it and save the issued certificate, PEM-decoded, to \`~/cka-answers/$1-$2.crt\`. Then let user \`$2\` **view** (read-only) everything in namespace \`$1\` with RoleBinding \`$2-view\`, using the built-in \`view\` ClusterRole.
Q
}
mt_csr_setup() {
  reset_ns "$1"; kubectl delete csr "$2" --ignore-not-found >/dev/null; rm -f "${CKA_ANS:?}/${1:?}-${2:?}.crt"
  d="${CKA_WORK:?}/${1:?}"; rm -rf "${d:?}"; mkdir -p "$d"
  openssl genrsa -out "$d/$2.key" 2048 2>/dev/null; openssl req -new -key "$d/$2.key" -subj "/CN=$2" -out "$d/$2.csr" 2>/dev/null
  kubectl apply -f - >/dev/null <<Y
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: $2}
spec: {request: $(base64 < "$d/$2.csr" | tr -d '\n'), signerName: kubernetes.io/kube-apiserver-client, usages: [client auth]}
Y
}
mt_csr_verify() {
  check "csr approved" sh -c "kubectl get csr $2 -o jsonpath='{.status.conditions[*].type}' | grep -q Approved"
  check_eq "certificate saved" "$(cat "$CKA_ANS/$1-$2.crt" 2>/dev/null)" "$(kj csr "$2" '{.status.certificate}' | base64 --decode 2>/dev/null)"
  check "$2 can list pods in $1" kubectl auth can-i list pods -n "$1" --as "$2"
  check "$2 cannot delete pods in $1" sh -c "! kubectl auth can-i delete pods -n $1 --as $2"
  check_eq "rolebinding uses ClusterRole view" "$(kj -n "$1" rolebinding "$2-view" '{.roleRef.kind}/{.roleRef.name}')" "ClusterRole/view"
}
mt_csr_sol() { cat <<S
\`\`\`bash
k certificate approve $2
k get csr $2 -o jsonpath='{.status.certificate}' | base64 --decode > ~/cka-answers/$1-$2.crt
k -n $1 create rolebinding $2-view --clusterrole=view --user=$2
\`\`\`
S
}

mt_etcdsnap_q() { cat <<Q
On the control-plane node, save an etcd snapshot to \`$1\`. The etcd certificates are in \`/etc/kubernetes/pki/etcd/\`. The snapshot must pass \`etcdutl snapshot status\`.
Q
}
mt_etcdsnap_setup() { "$CKA_ROOT/scripts/components/node-tools.sh" >/dev/null; nexec "$(control_plane_node)" "f='$1'; case \"\$f\" in /root/*.db) rm -f \"\$f\";; esac" >/dev/null; }
mt_etcdsnap_verify() { check "snapshot $1 valid" nexec "$(control_plane_node)" "etcdutl snapshot status $1"; }
mt_etcdsnap_sol() { cat <<S
\`\`\`bash
ssh <cp>; sudo -i
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \\
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save $1
etcdutl snapshot status $1 -w table
\`\`\`
S
}

mt_helminstall_q() { cat <<Q
Add the Helm repo \`podinfo\` (\`https://stefanprodan.github.io/podinfo\`) and install chart \`podinfo/podinfo\` version **$PODINFO_CHART_VERSION** as release \`$2\` in namespace \`$1\`, with \`replicaCount=$3\`.
Q
}
mt_helminstall_setup() { "$CKA_ROOT/scripts/components/helm.sh" >/dev/null; helm -n "$1" uninstall "$2" >/dev/null 2>&1 || true; reset_ns "$1"; }
mt_helminstall_verify() {
  check "release $2 deployed with chart podinfo-$PODINFO_CHART_VERSION" sh -c "helm -n $1 list 2>/dev/null | grep -E '^$2[[:space:]]' | grep -q 'podinfo-$PODINFO_CHART_VERSION'"
  check_retry "$3 replicas ready" 90 deploy_ready "$1" "$2-podinfo" "$3"
}
mt_helminstall_sol() { cat <<S
\`\`\`bash
helm repo add podinfo https://stefanprodan.github.io/podinfo && helm repo update
helm install $2 podinfo/podinfo -n $1 --version $PODINFO_CHART_VERSION --set replicaCount=$3
\`\`\`
S
}

mt_helmrollback_q() { cat <<Q
Release \`$2\` in namespace \`$1\` runs chart podinfo $PODINFO_CHART_VERSION. Upgrade it to **$PODINFO_CHART_VERSION_NEW** with \`replicaCount=3\`, keeping the other values. Then roll back to revision **1**.
Q
}
mt_helmrollback_setup() {
  "$CKA_ROOT/scripts/components/helm.sh" >/dev/null; helm -n "$1" uninstall "$2" >/dev/null 2>&1 || true; reset_ns "$1"
  helm repo add podinfo https://stefanprodan.github.io/podinfo --force-update >/dev/null 2>&1; helm repo update podinfo >/dev/null 2>&1
  helm install "$2" podinfo/podinfo -n "$1" --version "$PODINFO_CHART_VERSION" --set ui.message=mock >/dev/null
}
mt_helmrollback_verify() {
  h=$(helm -n "$1" history "$2" 2>/dev/null)
  check "revision 2 is chart $PODINFO_CHART_VERSION_NEW" sh -c "echo '$h' | awk '\$1==2' | grep -q 'podinfo-$PODINFO_CHART_VERSION_NEW'"
  check "latest revision is 'Rollback to 1'" sh -c "echo '$h' | tail -1 | grep -qi 'rollback to 1'"
  check "values kept (ui.message=mock)" sh -c "helm -n $1 get values $2 | grep -q 'message: mock'"
}
mt_helmrollback_sol() { cat <<S
\`\`\`bash
helm -n $1 upgrade $2 podinfo/podinfo --version $PODINFO_CHART_VERSION_NEW --reuse-values --set replicaCount=3
helm -n $1 rollback $2 1
\`\`\`
S
}

mt_kustomize_q() { cat <<Q
A Kustomize base is in \`~/cka-labs/$1/base\`. Create an overlay in \`~/cka-labs/$1/overlay\` that deploys it into namespace \`$1\` with name prefix \`mock-\`, **2** replicas of Deployment \`web\` and the label \`env=mock\`. Apply it with \`kubectl apply -k\`.
Q
}
mt_kustomize_setup() {
  reset_ns "$1"; d="${CKA_WORK:?}/${1:?}"; rm -rf "${d:?}"; mkdir -p "$d/base"
  kubectl create deploy web --image="$IMG_NGINX" --dry-run=client -o yaml > "$d/base/deploy.yaml"
  printf 'resources: [deploy.yaml]\n' > "$d/base/kustomization.yaml"
}
mt_kustomize_verify() {
  check_retry "deploy mock-web 2/2" 60 deploy_ready "$1" mock-web 2
  check_eq "label env=mock" "$(kj -n "$1" deploy mock-web '{.metadata.labels.env}')" "mock"
  check "overlay builds" kubectl kustomize "$CKA_WORK/$1/overlay"
}
mt_kustomize_sol() { cat <<S
\`\`\`bash
mkdir -p ~/cka-labs/$1/overlay && cat > ~/cka-labs/$1/overlay/kustomization.yaml <<'Y'
resources: [../base]
namespace: $1
namePrefix: mock-
labels: [{pairs: {env: mock}}]
replicas: [{name: web, count: 2}]
Y
k apply -k ~/cka-labs/$1/overlay
\`\`\`
S
}

mt_tokenhash_q() { cat <<Q
On the control plane, create a kubeadm bootstrap token with TTL **3h** and description \`$1\`. Write the cluster CA's \`--discovery-token-ca-cert-hash\` value (\`sha256:...\`) to \`~/cka-answers/$1-hash.txt\`.
Q
}
mt_tokenhash_setup() { rm -f "${CKA_ANS:?}/${1:?}-hash.txt"; }
mt_tokenhash_verify() {
  cp=$(control_plane_node)
  check "token with description $1 exists" nexec "$cp" "kubeadm token list | grep -q $1"
  h=sha256:$(nexec "$cp" "openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl pkey -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //'" 2>/dev/null | tail -1)
  check_eq "hash file" "$(tr -d '[:space:]' < "$CKA_ANS/$1-hash.txt" 2>/dev/null)" "$h"
}
mt_tokenhash_sol() { cat <<S
\`\`\`bash
ssh <cp> sudo kubeadm token create --ttl 3h --description $1
ssh <cp> "sudo openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //'"
echo sha256:<hex> > ~/cka-answers/$1-hash.txt
\`\`\`
S
}

mt_crd_q() { cat <<Q
A CRD for kind \`Database\` (group \`mock.cka.io\`) is installed. In namespace \`$1\`, create a \`Database\` named \`orders\` with \`spec.engine: postgres\` and \`spec.replicas: 3\`. Write the names of all CRDs in group \`mock.cka.io\` to \`~/cka-answers/$1-crds.txt\`.
Q
}
mt_crd_setup() {
  reset_ns "$1"; rm -f "${CKA_ANS:?}/${1:?}-crds.txt"
  kubectl apply -f - >/dev/null <<'Y'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: databases.mock.cka.io}
spec:
  group: mock.cka.io
  scope: Namespaced
  names: {plural: databases, singular: database, kind: Database, shortNames: [db]}
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              engine: {type: string, enum: [postgres, mysql]}
              replicas: {type: integer, minimum: 1}
Y
}
mt_crd_verify() {
  check_eq "Database orders" "$(kj -n "$1" databases.mock.cka.io orders '{.spec.engine}/{.spec.replicas}')" "postgres/3"
  check_eq "crd list file" "$(tr -d '[:space:]' < "$CKA_ANS/$1-crds.txt" 2>/dev/null)" "databases.mock.cka.io"
}
mt_crd_sol() { cat <<S
\`\`\`bash
k explain database.spec
cat <<Y | k apply -f -
apiVersion: mock.cka.io/v1
kind: Database
metadata: {name: orders, namespace: $1}
spec: {engine: postgres, replicas: 3}
Y
k get crd -o jsonpath='{range .items[?(@.spec.group=="mock.cka.io")]}{.metadata.name}{"\n"}{end}' > ~/cka-answers/$1-crds.txt
\`\`\`
S
}

mt_drain_q() { cat <<Q
Drain the **first worker node** for maintenance (pods in namespace \`$1\` include a bare pod, which may be deleted), then make it schedulable again. Deployment \`$1/web\` must end with 3/3 ready pods.
Q
}
mt_drain_setup() {
  w=$(first_worker); reset_ns "$1"; kubectl uncordon "$w" >/dev/null 2>&1 || true
  kubectl -n "$1" apply -f - >/dev/null <<Y
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  replicas: 3
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: nginx, image: $IMG_NGINX}]
---
apiVersion: v1
kind: Pod
metadata: {name: bare}
spec: {nodeName: $w, containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "86400"]}]}
Y
}
mt_drain_verify() {
  w=$(first_worker)
  check "bare pod deleted (drain ran with --force)" sh -c "! kubectl -n $1 get pod bare"
  check_eq "$w schedulable" "$(kj node "$w" '{.spec.unschedulable}')" ""
  check_retry "web 3/3" 60 deploy_ready "$1" web 3
}
mt_drain_reset() { kubectl uncordon "$(first_worker)" >/dev/null 2>&1 || true; }
mt_drain_sol() { cat <<S
\`\`\`bash
k drain <worker> --ignore-daemonsets --delete-emptydir-data --force
k uncordon <worker>
\`\`\`
S
}
