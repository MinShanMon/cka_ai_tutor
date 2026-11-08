# 05 · Troubleshooting (30%)

This is the biggest domain. Almost every task follows the same loop: **observe → narrow down → read the evidence → fix → confirm**. You get speed from always checking things in the same order.

| Competency | Labs |
|---|---|
| Troubleshoot clusters and nodes | 10 node NotReady · 11 broken kubelet config |
| Troubleshoot cluster components | 12 kube-apiserver manifest · 13 scheduler / controller-manager · 14 etcd |
| Monitor cluster and application resource usage | 07 metrics-server + `kubectl top` · 06 quota exhaustion |
| Manage and evaluate container output streams | 09 logs, `crictl`, `journalctl` |
| Troubleshoot services and networking | 04 Service selector/targetPort · 05 DNS · 08 NetworkPolicy |
| Application failures | 01 Pending · 02 CrashLoopBackOff · 03 ImagePullBackOff |

## Mental model: where does it break?

```mermaid
flowchart TD
  A[kubectl works?] -- no --> CP[Control plane problem<br/>ssh to the control-plane node]
  CP --> CP1[crictl ps -a: is kube-apiserver / etcd running?]
  CP1 --> CP2[crictl logs ID · /var/log/pods/ · journalctl -u kubelet]
  CP2 --> CP3[fix /etc/kubernetes/manifests/*.yaml<br/>kubelet re-creates static pods by itself]
  A -- yes --> N[kubectl get nodes: all Ready?]
  N -- no --> K[ssh node: systemctl status kubelet containerd<br/>journalctl -u kubelet -e]
  N -- yes --> P[kubectl get pods -A: anything not Running?]
  P -- Pending --> S[describe pod: Events → scheduler reason<br/>resources · taints · nodeSelector · PVC]
  P -- ImagePull --> I[describe: image name / tag / registry / pull secret]
  P -- CrashLoop --> C[logs --previous · describe Last State<br/>exit code, OOMKilled, probes, config]
  P -- Running but broken --> SV[Service → endpoints → DNS → NetworkPolicy]
```

## Four reflexes

1. **`kubectl describe` before anything else.** The Events at the bottom name the component that complained and the reason.
2. **`kubectl logs <pod> --previous`** for anything that restarts. The current container often hasn't logged anything yet.
3. **When the API server is down, kubectl can't help.** Go to the node:
   - `crictl ps -a` and `crictl logs <id>` for containers
   - `journalctl -u kubelet` for the kubelet
   - `/var/log/pods/` for the log files themselves
4. **Static pods are files.** The kubelet watches `/etc/kubernetes/manifests/` and restarts a pod when its file changes. Keep backups *outside* that directory: the kubelet runs every manifest file in it, whatever the file is called.

## Exit codes and reasons

| Signal | Meaning |
|---|---|
| `OOMKilled`, exit 137 | Memory limit too low, or a memory leak |
| Exit 1 / 2 | The app failed: bad config, missing file, bad arguments |
| Exit 127 | Command not found |
| Exit 126 | File isn't executable |
| `CreateContainerConfigError` | A ConfigMap or Secret, or a key in one, is missing |
| `ErrImagePull` / `ImagePullBackOff` | Wrong image name/tag/registry, auth failure, or no network |
| Liveness probe failed → restarts | Wrong probe port or path, or the app starts too slowly |
| `FailedScheduling: Insufficient cpu` | Requests are bigger than any node's free capacity |
| `had untolerated taint` | The pod is missing a toleration |
| `didn't match Pod's node affinity/selector` | Wrong node label or nodeSelector |
| `pod has unbound immediate PersistentVolumeClaims` | PVC problem: no StorageClass or no matching PV |

## Docs (allowed in the exam)

- Debug Pods: https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/
- Debug Services: https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/
- Debug a running pod: https://kubernetes.io/docs/tasks/debug/debug-application/debug-running-pod/
- Determine the reason for pod failure: https://kubernetes.io/docs/tasks/debug/debug-application/determine-reason-pod-failure/
- Troubleshooting clusters: https://kubernetes.io/docs/tasks/debug/debug-cluster/
- crictl: https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/
- DNS debugging: https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/
- Resource metrics pipeline: https://kubernetes.io/docs/tasks/debug/debug-cluster/resource-metrics-pipeline/
- Logging architecture: https://kubernetes.io/docs/concepts/cluster-administration/logging/
- Static pods: https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/
- Operating etcd: https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/
- Kubelet config reference: https://kubernetes.io/docs/reference/config-api/kubelet-config.v1beta1/
