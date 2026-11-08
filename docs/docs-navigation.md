# Docs navigation (allowed sites only)

During the exam you may use https://kubernetes.io/docs, https://kubernetes.io/blog, https://helm.sh/docs and https://gateway-api.sigs.k8s.io, plus the links inside each question. Learn **where** these pages are, so finding one takes under 20 seconds.

| Need | Page | Search term |
|---|---|---|
| kubectl one-liners | /docs/reference/kubectl/quick-reference/ | `cheat sheet` |
| PV / PVC / pod YAML | /docs/tasks/configure-pod-container/configure-persistent-volume-storage/ | `persistent volume storage` |
| StorageClass default | /docs/tasks/administer-cluster/change-default-storage-class/ | `default storage class` |
| NetworkPolicy examples | /docs/concepts/services-networking/network-policies/ | `network policies` |
| Ingress (with TLS) | /docs/concepts/services-networking/ingress/ | `ingress` |
| Gateway / HTTPRoute | /docs/concepts/services-networking/gateway/ + gateway-api.sigs.k8s.io/guides/ | `gateway` |
| Service DNS names | /docs/concepts/services-networking/dns-pod-service/ | `dns pod service` |
| CoreDNS customisation | /docs/tasks/administer-cluster/dns-custom-nameservers/ | `customizing dns` |
| DNS debugging | /docs/tasks/administer-cluster/dns-debugging-resolution/ | `debugging dns` |
| Probes | /docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/ | `liveness` |
| Affinity / anti-affinity | /docs/concepts/scheduling-eviction/assign-pod-node/ | `affinity` |
| Taints | /docs/concepts/scheduling-eviction/taint-and-toleration/ | `taint` |
| PriorityClass | /docs/concepts/scheduling-eviction/pod-priority-preemption/ | `priorityclass` |
| HPA v2 | /docs/tasks/run-application/horizontal-pod-autoscale-walkthrough/ | `hpa walkthrough` |
| In-place resize | /docs/tasks/configure-pod-container/resize-container-resources/ | `resize container` |
| LimitRange / Quota | /docs/concepts/policy/limit-range/ · /docs/concepts/policy/resource-quotas/ | `limitrange` |
| RBAC | /docs/reference/access-authn-authz/rbac/ | `rbac` |
| CSR for a user | /docs/reference/access-authn-authz/certificate-signing-requests/ | `certificate signing` (section "Normal user") |
| ServiceAccounts | /docs/tasks/configure-pod-container/configure-service-account/ | `service account` |
| etcd backup/restore | /docs/tasks/administer-cluster/configure-upgrade-etcd/ | `etcd backup` |
| kubeadm upgrade | /docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/ | `upgrading kubeadm` |
| Change apt repo minor | /docs/tasks/administer-cluster/kubeadm/change-package-repository/ | `package repository` |
| kubeadm join + CA hash | /docs/reference/setup-tools/kubeadm/kubeadm-join/ | `kubeadm join` |
| Node prerequisites | /docs/setup/production-environment/container-runtimes/ | `container runtimes` |
| Static pods | /docs/tasks/configure-pod-container/static-pod/ | `static pod` |
| Drain safely | /docs/tasks/administer-cluster/safely-drain-node/ | `drain` |
| crictl | /docs/tasks/debug/debug-cluster/crictl/ | `crictl` |
| Debug pods / services | /docs/tasks/debug/debug-application/ | `debug pods` |
| CRDs | /docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/ | `custom resource definition` |
| Kustomize | /docs/tasks/manage-kubernetes-objects/kustomization/ | `kustomize` |
| Helm commands | helm.sh/docs/helm/ | (helm.sh) |

**Tip:** `kubectl explain <kind>.<field> --recursive | less` is often faster than any web page.
