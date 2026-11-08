# Cluster Architecture quiz

1. Which object lets a ServiceAccount read pods in **one** namespace using the built-in `view` role?
   <details><summary>Answer</summary>A RoleBinding in that namespace that references ClusterRole `view`.</details>
2. How do you test whether ServiceAccount `ci` in namespace `build` can create deployments?
   <details><summary>Answer</summary>`kubectl auth can-i create deployments -n build --as system:serviceaccount:build:ci`</details>
3. What `signerName` does a CSR for a human user's client certificate need?
   <details><summary>Answer</summary>`kubernetes.io/kube-apiserver-client`, with usage `client auth`.</details>
4. What is the upgrade order for kubeadm, kubelet and kubectl on the first control plane?
   <details><summary>Answer</summary>Upgrade the kubeadm package, run `kubeadm upgrade plan`, then `kubeadm upgrade apply`. Then drain, upgrade the kubelet and kubectl, `daemon-reload` + restart the kubelet, and uncordon.</details>
5. What do worker nodes run instead of `kubeadm upgrade apply`?
   <details><summary>Answer</summary>`kubeadm upgrade node`</details>
6. Can you skip a minor version (1.35 → 1.37)?
   <details><summary>Answer</summary>No. Upgrade one minor version at a time.</details>
7. Which tool restores an etcd snapshot on etcd 3.6+?
   <details><summary>Answer</summary>`etcdutl snapshot restore`. The restore command was removed from etcdctl. `etcdctl snapshot save` still works for backups.</details>
8. After restoring to `/var/lib/etcd-restore`, what must you change?
   <details><summary>Answer</summary>The `hostPath` of the etcd-data volume in `/etc/kubernetes/manifests/etcd.yaml`, or `--data-dir` together with the mount.</details>
9. A join token expired. How do you get a new full join command?
   <details><summary>Answer</summary>`kubeadm token create --print-join-command` on a control-plane node.</details>
10. Which three kernel/sysctl settings does a kubeadm node need, besides swap being off?
    <details><summary>Answer</summary>The `overlay` and `br_netfilter` modules, plus `net.bridge.bridge-nf-call-iptables=1` and `net.ipv4.ip_forward=1`. Usually also `net.bridge.bridge-nf-call-ip6tables=1`.</details>
11. Why should an HA control plane have an odd number of etcd members?
    <details><summary>Answer</summary>Quorum is (n/2)+1. Four members tolerate one failure, the same as three, so the extra member adds no fault tolerance.</details>
12. What does `helm rollback web 1` produce in `helm history`?
    <details><summary>Answer</summary>A **new** revision (e.g. 3) whose config equals revision 1.</details>
13. In Kustomize, what makes a ConfigMap name change when its content changes?
    <details><summary>Answer</summary>`configMapGenerator` appends a content hash. References in the Deployment are rewritten to match, which triggers a rollout.</details>
14. Where does the kubelet learn which CRI socket to use?
    <details><summary>Answer</summary>`containerRuntimeEndpoint` in `/var/lib/kubelet/config.yaml`. On older setups it's the `--container-runtime-endpoint` flag in `kubeadm-flags.env`.</details>
15. What is an operator?
    <details><summary>Answer</summary>A controller plus CRDs that encode operational knowledge. It watches custom resources and reconciles real state toward them (e.g. cert-manager turns Certificate objects into TLS Secrets).</details>
