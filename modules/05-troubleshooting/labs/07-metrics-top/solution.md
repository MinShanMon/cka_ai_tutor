# Solution 05-07

```bash
k top nodes                                         # error: Metrics API not available
k get apiservice v1beta1.metrics.k8s.io             # AVAILABLE False (MissingEndpoints / FailedDiscoveryCheck)
k -n kube-system logs deploy/metrics-server | tail  # x509: cannot validate certificate for <node-ip>
k -n kube-system patch deploy metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
k -n kube-system rollout status deploy metrics-server
k top nodes                                         # wait ~60s
```

```bash
k top pods -n t07 --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > ~/cka-answers/t07-top-pod.txt   # burner
k top pod duo -n t07 --containers --no-headers | sort -k4 -h | tail -1 | awk '{print $2}' > ~/cka-answers/t07-container.txt  # hog
k top nodes --sort-by=cpu > ~/cka-answers/t07-nodes.txt
```

`--kubelet-insecure-tls` is fine for labs. In production you'd enable `serverTLSBootstrap: true` in the kubelet config and approve the kubelet-serving CSRs instead.
