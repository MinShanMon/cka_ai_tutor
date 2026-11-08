# Cluster Architecture cheatsheet

## RBAC
```bash
k create role pod-reader --verb=get,list,watch --resource=pods,pods/log -n NS
k create clusterrole node-viewer --verb=get,list,watch --resource=nodes
k create rolebinding rb --role=pod-reader --user=jane -n NS
k create rolebinding rb2 --clusterrole=view --serviceaccount=NS:sa -n NS
k create clusterrolebinding crb --clusterrole=node-viewer --serviceaccount=NS:sa
k auth can-i delete pods -n NS --as jane
k auth can-i list nodes --as system:serviceaccount:NS:sa
k auth can-i --list -n NS --as jane
k create sa sa1 -n NS ; k set serviceaccount deploy/web sa1 -n NS
k create token sa1 -n NS --duration=1h
```

## CSR (new user certificate)
```bash
openssl genrsa -out jane.key 2048
openssl req -new -key jane.key -subj "/CN=jane/O=devs" -out jane.csr
cat <<EOF2 | k apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: jane}
spec:
  request: $(base64 < jane.csr | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  usages: [client auth]
EOF2
k certificate approve jane
k get csr jane -o jsonpath='{.status.certificate}' | base64 --decode > jane.crt
k config set-credentials jane --client-key=jane.key --client-certificate=jane.crt --embed-certs
k config set-context jane --cluster=$(k config view -o jsonpath='{.clusters[0].name}') --user=jane
```

## kubeadm
```bash
kubeadm token list ; kubeadm token create --print-join-command [--ttl 2h]
kubeadm certs check-expiration ; kubeadm certs renew all
kubeadm upgrade plan ; kubeadm upgrade apply v1.37.2 ; kubeadm upgrade node
apt-mark unhold kubeadm && apt-get update && apt-get install -y kubeadm='1.37.2-*' && apt-mark hold kubeadm
k drain N --ignore-daemonsets --delete-emptydir-data ; k uncordon N
```

## etcd (on the control plane, as root)
```bash
export ETCDCTL_API=3 E="--endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key"
etcdctl $E snapshot save /root/backup.db
etcdutl snapshot status /root/backup.db -w table
etcdutl snapshot restore /root/backup.db --data-dir /var/lib/etcd-restore   # etcd >= 3.6: etcdutl
# then: /etc/kubernetes/manifests/etcd.yaml -> hostPath path: /var/lib/etcd-restore
etcdctl $E member list -w table ; etcdctl $E endpoint health
```

## Helm / Kustomize
```bash
helm repo add NAME URL ; helm repo update ; helm search repo NAME/CHART --versions
helm install REL NAME/CHART -n NS --create-namespace --version V --set k=v -f values.yaml
helm upgrade REL NAME/CHART -n NS --reuse-values --set replicaCount=3
helm history REL -n NS ; helm rollback REL 1 -n NS ; helm get values REL -n NS
helm template REL NAME/CHART --version V > out.yaml ; helm show values NAME/CHART
k kustomize DIR ; k apply -k DIR ; k delete -k DIR
```

## CRDs / extension interfaces
```bash
k get crd ; k api-resources --api-group=cert-manager.io ; k explain certificate.spec
ls /etc/cni/net.d/ /opt/cni/bin/ ; k get csidrivers,csinodes
crictl info | head ; k get nodes -o wide            # CONTAINER-RUNTIME column
```
