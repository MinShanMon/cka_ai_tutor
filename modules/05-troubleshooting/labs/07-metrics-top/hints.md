## Hint 1
"Metrics API not available" means the `v1beta1.metrics.k8s.io` APIService isn't served. Check the chain in order:
```bash
k get apiservice v1beta1.metrics.k8s.io
k -n kube-system get pods -l k8s-app=metrics-server
k -n kube-system logs deploy/metrics-server
```

## Hint 2
The logs show x509 / "cannot validate certificate" errors when scraping kubelets. kubeadm kubelets serve self-signed certificates, so metrics-server needs a flag to skip verifying them, or the kubelets need properly signed serving certs.

## Hint 3
```bash
k -n kube-system edit deploy metrics-server      # args: add  - --kubelet-insecure-tls
k top pods -n t07 --sort-by=cpu
k top pod duo -n t07 --containers
k top nodes --sort-by=cpu > ~/cka-answers/t07-nodes.txt
```
