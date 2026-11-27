# shellcheck shell=bash
# Mock task types: Storage.

_pv_del() { kubectl patch pv "$1" -p '{"metadata":{"finalizers":null}}' >/dev/null 2>&1 || true; kubectl delete pv "$1" --ignore-not-found --wait=false >/dev/null; }

mt_pvpvc_q() { cat <<Q
Create PersistentVolume \`$1-pv\` with 1Gi, \`ReadWriteOnce\`, reclaim policy \`Retain\`, StorageClass \`$2\` and hostPath \`/mnt/$1\`. In namespace \`$1\`, create PVC \`$1-pvc\` (500Mi, RWO, class \`$2\`) and pod \`storage-pod\` (nginx:1.30-alpine) that mounts PVC \`$1-pvc\` at \`/usr/share/nginx/html\`.
Q
}
mt_pvpvc_setup() { reset_ns "$1"; _pv_del "$1-pv"; }
mt_pvpvc_verify() {
  check_eq "pv spec" "$(kj pv "$1-pv" '{.spec.capacity.storage}/{.spec.accessModes[0]}/{.spec.persistentVolumeReclaimPolicy}/{.spec.storageClassName}')" "1Gi/ReadWriteOnce/Retain/$2"
  check_eq "pvc bound to $1-pv" "$(kj -n "$1" pvc "$1-pvc" '{.status.phase}/{.spec.volumeName}')" "Bound/$1-pv"
  check_retry "storage-pod Running" 60 sh -c "[ \"\$(kubectl -n $1 get pod storage-pod -o jsonpath='{.status.phase}')\" = Running ]"
}
mt_pvpvc_sol() { cat <<S
\`\`\`yaml
apiVersion: v1
kind: PersistentVolume
metadata: {name: $1-pv}
spec: {capacity: {storage: 1Gi}, accessModes: [ReadWriteOnce], persistentVolumeReclaimPolicy: Retain, storageClassName: $2, hostPath: {path: /mnt/$1}}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $1-pvc, namespace: $1}
spec: {storageClassName: $2, accessModes: [ReadWriteOnce], resources: {requests: {storage: 500Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: storage-pod, namespace: $1}
spec:
  containers: [{name: web, image: nginx:1.30-alpine, volumeMounts: [{name: d, mountPath: /usr/share/nginx/html}]}]
  volumes: [{name: d, persistentVolumeClaim: {claimName: $1-pvc}}]
\`\`\`
S
}

mt_scdyn_q() { cat <<Q
Create StorageClass \`$2\` (provisioner \`rancher.io/local-path\`, \`volumeBindingMode: WaitForFirstConsumer\`, reclaim \`Delete\`). In namespace \`$1\`, create PVC \`data\` (200Mi, RWO) using StorageClass \`$2\`, and pod \`user\` (busybox:1.37, \`sleep 3600\`) mounting PVC \`data\` at \`/data\`. The PVC must become Bound.
Q
}
mt_scdyn_setup() { "$CKA_ROOT/scripts/components/local-path.sh" >/dev/null; reset_ns "$1"; kubectl delete sc "$2" --ignore-not-found >/dev/null; }
mt_scdyn_verify() {
  check_eq "sc spec" "$(kj sc "$2" '{.provisioner}/{.volumeBindingMode}/{.reclaimPolicy}')" "rancher.io/local-path/WaitForFirstConsumer/Delete"
  check_retry "pvc data Bound with class $2" 60 sh -c "[ \"\$(kubectl -n $1 get pvc data -o jsonpath='{.status.phase}/{.spec.storageClassName}')\" = 'Bound/$2' ]"
}
mt_scdyn_sol() { cat <<S
\`\`\`yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: $2}
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Delete
\`\`\`
Then create PVC \`data\` with \`storageClassName: $2\`, and a pod that mounts it.
S
}

mt_scdefault_q() { cat <<Q
Create StorageClass \`$1-default\` (provisioner \`rancher.io/local-path\`, \`WaitForFirstConsumer\`) and make it the **only** default class. In namespace \`$1\`, create PVC \`nocls\` (100Mi, RWO) **without** \`storageClassName\`. It must get StorageClass \`$1-default\`. Create pod \`user\` (busybox:1.37, \`sleep 3600\`) mounting PVC \`nocls\` at \`/data\`, so the PVC becomes Bound.
Q
}
mt_scdefault_setup() { "$CKA_ROOT/scripts/components/local-path.sh" >/dev/null; reset_ns "$1"; kubectl delete sc "$1-default" --ignore-not-found >/dev/null; }
mt_scdefault_verify() {
  d=$(kubectl get sc -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}{"\n"}{end}' | grep '=true$' | cut -d= -f1 | tr '\n' ' ')
  check_eq "only default: $1-default" "$d" "$1-default "
  check_retry "nocls Bound with $1-default" 60 sh -c "[ \"\$(kubectl -n $1 get pvc nocls -o jsonpath='{.status.phase}/{.spec.storageClassName}')\" = 'Bound/$1-default' ]"
}
mt_scdefault_reset() {
  kubectl patch sc "$1-default" -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}' >/dev/null 2>&1 || true
  kubectl patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}' >/dev/null 2>&1 || true
}
mt_scdefault_sol() { cat <<S
\`\`\`bash
k patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
# StorageClass $1-default with annotation storageclass.kubernetes.io/is-default-class: "true", then the PVC + pod
\`\`\`
S
}

mt_pvcexpand_q() { cat <<Q
In namespace \`$1\`, PVC \`grow\` (100Mi) uses StorageClass \`$1-sc\`. Expand it to **300Mi**. Enable whatever the class needs for that first.
Q
}
mt_pvcexpand_setup() {
  "$CKA_ROOT/scripts/components/local-path.sh" >/dev/null; reset_ns "$1"; kubectl delete sc "$1-sc" --ignore-not-found >/dev/null
  kubectl apply -f - >/dev/null <<Y
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: $1-sc}
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: grow, namespace: $1}
spec: {storageClassName: $1-sc, accessModes: [ReadWriteOnce], resources: {requests: {storage: 100Mi}}}
---
apiVersion: v1
kind: Pod
metadata: {name: user, namespace: $1}
spec:
  containers: [{name: c, image: $IMG_BUSYBOX, command: [sleep, "3600"], volumeMounts: [{name: d, mountPath: /data}]}]
  volumes: [{name: d, persistentVolumeClaim: {claimName: grow}}]
Y
}
mt_pvcexpand_verify() {
  check_eq "sc allows expansion" "$(kj sc "$1-sc" '{.allowVolumeExpansion}')" "true"
  check_eq "pvc requests 300Mi" "$(kj -n "$1" pvc grow '{.spec.resources.requests.storage}')" "300Mi"
}
mt_pvcexpand_sol() { cat <<S
\`\`\`bash
k patch sc $1-sc -p '{"allowVolumeExpansion":true}'
k -n $1 patch pvc grow -p '{"spec":{"resources":{"requests":{"storage":"300Mi"}}}}'
\`\`\`
S
}

mt_pvname_q() { cat <<Q
Two PVs with class \`manual\` exist: \`$1-small\` (600Mi) and \`$1-big\` (2Gi). In namespace \`$1\`, create PVC \`claim\` (500Mi, RWO, class \`manual\`) that binds to **\`$1-big\`**.
Q
}
mt_pvname_setup() {
  reset_ns "$1"; _pv_del "$1-small"; _pv_del "$1-big"; sleep 2
  for p in small:600Mi big:2Gi; do
    printf 'apiVersion: v1\nkind: PersistentVolume\nmetadata: {name: %s}\nspec: {capacity: {storage: %s}, accessModes: [ReadWriteOnce], persistentVolumeReclaimPolicy: Retain, storageClassName: manual, hostPath: {path: /mnt/%s}}\n' "$1-${p%%:*}" "${p#*:}" "$1-${p%%:*}" | kubectl apply -f - >/dev/null
  done
}
mt_pvname_verify() {
  check_eq "claim Bound to $1-big" "$(kj -n "$1" pvc claim '{.status.phase}/{.spec.volumeName}')" "Bound/$1-big"
  check_eq "$1-small still Available" "$(kj pv "$1-small" '{.status.phase}')" "Available"
}
mt_pvname_sol() { cat <<S
PVC with \`spec.volumeName: $1-big\`. Without it, the binder picks the smallest PV that fits, which is \`$1-small\`.
S
}

mt_emptydir_q() { cat <<Q
In namespace \`$1\`, create pod \`duo\` with two busybox:1.37 containers that share an **emptyDir** (medium Memory, sizeLimit 32Mi) at \`/shared\`. Container \`w\` runs \`sh -c 'while true; do date > /shared/now; sleep 2; done'\`; container \`r\` runs \`sleep 3600\`.
Q
}
mt_emptydir_setup() { reset_ns "$1"; }
mt_emptydir_verify() {
  check_eq "emptyDir Memory 32Mi" "$(kj -n "$1" pod duo '{.spec.volumes[0].emptyDir.medium}/{.spec.volumes[0].emptyDir.sizeLimit}')" "Memory/32Mi"
  check_retry "r sees /shared/now" 40 sh -c "kubectl -n $1 exec duo -c r -- cat /shared/now"
}
mt_emptydir_sol() { cat <<S
\`\`\`yaml
apiVersion: v1
kind: Pod
metadata: {name: duo, namespace: $1}
spec:
  volumes: [{name: s, emptyDir: {medium: Memory, sizeLimit: 32Mi}}]
  containers:
  - {name: w, image: busybox:1.37, command: ["sh","-c","while true; do date > /shared/now; sleep 2; done"], volumeMounts: [{name: s, mountPath: /shared}]}
  - {name: r, image: busybox:1.37, command: [sleep, "3600"], volumeMounts: [{name: s, mountPath: /shared}]}
\`\`\`
S
}
