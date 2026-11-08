# 01 · Cluster Architecture, Installation & Configuration (25%)

| Competency | Labs |
|---|---|
| Manage RBAC | 01 Roles/RoleBindings + CSR · 02 ServiceAccounts, ClusterRoles, `auth can-i` |
| Prepare underlying infrastructure | 07 node prerequisites (modules, sysctl, swap) |
| Create and manage clusters with kubeadm | 08 tokens + join · 11 upgrade |
| Manage the cluster lifecycle | 10 cordon/drain/uncordon · 11 upgrade · 09 etcd backup/restore |
| Highly available control plane | 07 (HA concepts + inspection), this page |
| Helm and Kustomize | 04 Helm · 05 Kustomize |
| Extension interfaces (CNI, CSI, CRI) | 06 |
| CRDs and operators | 03 cert-manager + a custom CRD |

## kubeadm cluster anatomy

```mermaid
flowchart LR
  subgraph CP[control plane node]
    K[kubelet<br/>systemd] -->|static pods from<br/>/etc/kubernetes/manifests| API[kube-apiserver :6443]
    K --> ETCD[(etcd :2379)]
    K --> SCH[kube-scheduler]
    K --> CM[kube-controller-manager]
    API <--> ETCD
    SCH --> API
    CM --> API
  end
  subgraph W[worker node]
    KW[kubelet] --> CRI[containerd<br/>CRI socket]
    KW --> API
    KP[kube-proxy DaemonSet] --> API
    CNI[CNI plugin<br/>/etc/cni/net.d] -.-> CRI
  end
```

| Path | What lives there |
|---|---|
| `/etc/kubernetes/manifests/` | Static pod manifests (control plane) |
| `/etc/kubernetes/pki/` | Cluster CA and component certificates. `pki/etcd/` holds etcd's |
| `/etc/kubernetes/{admin,kubelet,scheduler,controller-manager}.conf` | kubeconfigs |
| `/var/lib/kubelet/config.yaml` | KubeletConfiguration |
| `/var/lib/etcd` | etcd data (hostPath) |
| `kubectl -n kube-system get cm kubeadm-config -o yaml` | ClusterConfiguration: podSubnet, version, controlPlaneEndpoint |

## RBAC in one picture

```mermaid
flowchart LR
  S[Subject<br/>User · Group · ServiceAccount] -- RoleBinding<br/>(namespace) --> R[Role<br/>namespaced rules]
  S -- RoleBinding<br/>(namespace) --> CR[ClusterRole]
  S -- ClusterRoleBinding<br/>(cluster-wide) --> CR
```

A RoleBinding that points at a **ClusterRole** grants that ClusterRole's rules *in that namespace only*. This is how you reuse the built-in `view`, `edit` and `admin` roles.

## Upgrade order (kubeadm)

1. Change the apt repo to the new minor, then `apt-get install kubeadm=1.X.Y-*` (unhold it first, hold it again after).
2. `kubeadm upgrade plan`, then `kubeadm upgrade apply v1.X.Y` on the **first** control plane. Other control planes run `kubeadm upgrade node`.
3. `kubectl drain <cp> --ignore-daemonsets`, upgrade kubelet + kubectl, `systemctl daemon-reload && systemctl restart kubelet`, `kubectl uncordon`.
4. Each worker: upgrade kubeadm, `kubeadm upgrade node`, drain, upgrade kubelet + kubectl, restart kubelet, uncordon.

One minor version at a time. The kubelet may be up to 3 minors older than the API server, never newer.

## HA control plane: concepts you must be able to explain

- **Stacked etcd:** each control-plane node runs its own etcd member (the kubeadm default). **External etcd** runs on separate hosts.
- Put a **load balancer** in front of the API servers: `kubeadm init --control-plane-endpoint LB:6443 --upload-certs`.
- More control planes join with `kubeadm join LB:6443 --control-plane --certificate-key <key> --token ... --discovery-token-ca-cert-hash ...`.
- etcd needs a **quorum** of (n/2)+1, so run an odd number of members (3 or 5). Three members survive the loss of one.
- The scheduler and controller-manager use **leader election**. Only one is active; check the Leases in `kube-system`.

## Docs (allowed in the exam)

- RBAC: https://kubernetes.io/docs/reference/access-authn-authz/rbac/
- CSR / user certificates: https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/
- Service accounts: https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/
- kubeadm upgrade: https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/
- Changing the package repository: https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/change-package-repository/
- kubeadm join / token: https://kubernetes.io/docs/reference/setup-tools/kubeadm/kubeadm-join/ · https://kubernetes.io/docs/reference/setup-tools/kubeadm/kubeadm-token/
- Installing kubeadm (prerequisites): https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/
- Container runtimes (modules, sysctl, cgroup driver): https://kubernetes.io/docs/setup/production-environment/container-runtimes/
- HA topology: https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/ha-topology/ · https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/high-availability/
- etcd backup/restore: https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/#backing-up-an-etcd-cluster
- Safely drain a node: https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/
- Helm: https://helm.sh/docs/ · Kustomize: https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/
- CRDs: https://kubernetes.io/docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/ · Operators: https://kubernetes.io/docs/concepts/extend-kubernetes/operator/
- CNI / CSI / CRI: https://kubernetes.io/docs/concepts/extend-kubernetes/compute-storage-net/network-plugins/ · https://kubernetes.io/docs/concepts/storage/volumes/#csi · https://kubernetes.io/docs/concepts/architecture/cri/
