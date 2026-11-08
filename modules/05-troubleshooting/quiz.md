# Troubleshooting quiz

Answer from memory first, then open the details.

1. A pod is `Pending`. Which command and which part of its output do you check first?
   <details><summary>Answer</summary>`kubectl describe pod`, the Events section. The scheduler's FailedScheduling message lists why each node was rejected.</details>
2. A container is in CrashLoopBackOff and `kubectl logs` prints nothing. What next?
   <details><summary>Answer</summary>`kubectl logs --previous` shows the crashed instance. Then check `describe` → Last State: reason and exit code.</details>
3. What do exit code 137 and reason `OOMKilled` mean? How do you fix it?
   <details><summary>Answer</summary>The container went over its memory limit and was killed by SIGKILL. Raise `resources.limits.memory`, or fix the leak.</details>
4. A Service exists but `kubectl get endpointslices` shows no endpoints. What are the two most likely causes?
   <details><summary>Answer</summary>The selector doesn't match the pod labels, or the pods aren't Ready (a failing readiness probe).</details>
5. The Service has endpoints, but connections are refused. What do you check?
   <details><summary>Answer</summary>`targetPort`. It must match the port the container actually listens on, or a named `containerPort`.</details>
6. `kubectl` returns "connection refused" on 6443. Where do you look?
   <details><summary>Answer</summary>SSH to the control-plane node. Run `crictl ps -a | grep apiserver` and `crictl logs`, check `/var/log/pods/kube-system_kube-apiserver*`, then the manifest in `/etc/kubernetes/manifests/`.</details>
7. You fixed `/etc/kubernetes/manifests/kube-apiserver.yaml`. Do you need to restart anything?
   <details><summary>Answer</summary>No. The kubelet sees the file change and re-creates the static pod. Wait 30–90 seconds. If nothing happens, check `journalctl -u kubelet` for YAML parse errors.</details>
8. A node is `NotReady` with "Kubelet stopped posting node status". What are the first three commands on that node?
   <details><summary>Answer</summary>`systemctl status kubelet`, then `journalctl -u kubelet -e`, then `systemctl status containerd`.</details>
9. Where is the kubelet's config file, and where are its command-line flags on a kubeadm node?
   <details><summary>Answer</summary>The config is `/var/lib/kubelet/config.yaml`. The flags are in `/var/lib/kubelet/kubeadm-flags.env` and the systemd drop-in `10-kubeadm.conf`, which `systemctl cat kubelet` shows.</details>
10. Pods can reach Services by IP but not by name. What do you check?
    <details><summary>Answer</summary>CoreDNS pods and logs, the `coredns` ConfigMap (Corefile), and the `kube-dns` Service and its endpoints. Check the pod's `dnsPolicy` and `/etc/resolv.conf`, and whether a NetworkPolicy blocks egress to port 53.</details>
11. `kubectl top` says "Metrics API not available". What do you check?
    <details><summary>Answer</summary>Whether the metrics-server deployment is running and its logs: x509 or kubelet TLS errors usually mean `--kubelet-insecure-tls` is missing on kubeadm clusters. Then `kubectl get apiservice v1beta1.metrics.k8s.io`.</details>
12. A Deployment shows 0/3 pods and no pods exist at all. Where is the error?
    <details><summary>Answer</summary>On the ReplicaSet: `kubectl describe rs` shows events like quota exceeded or admission denied. Or the controller-manager isn't running.</details>
13. How do you see a pod's stdout without the API server?
    <details><summary>Answer</summary>On its node, use `crictl logs <id>`, or read `/var/log/pods/<ns>_<pod>_<uid>/<container>/0.log`.</details>
14. New pods stay Pending with **no events at all**. What's wrong?
    <details><summary>Answer</summary>No scheduler is running. Check the kube-scheduler static pod. (Also check whether the pod sets `schedulerName` to a scheduler that doesn't exist.)</details>
