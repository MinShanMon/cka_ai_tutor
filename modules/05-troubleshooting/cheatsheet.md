# Troubleshooting cheatsheet

## Workloads
```bash
k get pods -A | grep -vE 'Running|Completed'          # what is unhappy?
k get events -A --sort-by=.lastTimestamp | tail -20   # newest events last
k describe pod P | sed -n '/Events/,$p'
k logs P [-c C] --previous --tail=50                  # crashed container
k logs deploy/web --all-containers --since=10m
k get pod P -o jsonpath='{.status.containerStatuses[*].lastState}'
k debug -it P --image=busybox:1.37 --target=C         # ephemeral debug container
k run tmp --rm -it --image=busybox:1.37 --restart=Never -- sh   # throwaway client
```

## Services and DNS
```bash
k get svc,endpointslices -n NS -o wide                # no endpoints = selector/readiness problem
k get pods -n NS --show-labels                        # compare with svc .spec.selector
k get svc S -o jsonpath='{.spec.selector}{"\n"}{.spec.ports}'
k exec -it client -- wget -qO- -T2 http://svc.ns.svc.cluster.local:PORT
k exec -it client -- nslookup kubernetes.default
k -n kube-system get pods -l k8s-app=kube-dns; k -n kube-system logs -l k8s-app=kube-dns
k -n kube-system get cm coredns -o yaml
```

## Nodes and the control plane (ssh <node>, then sudo -i)
```bash
systemctl status kubelet containerd
journalctl -u kubelet -e --no-pager | tail -50        # -f to follow
systemctl cat kubelet                                  # unit + drop-ins (flags, kubeconfig path)
cat /var/lib/kubelet/config.yaml                       # KubeletConfiguration
cat /var/lib/kubelet/kubeadm-flags.env
crictl ps -a | grep -E 'apiserver|etcd|scheduler|controller'
crictl logs <container-id>                             # works when kubectl doesn't
ls /var/log/pods/ ; tail /var/log/pods/kube-system_kube-apiserver-*/kube-apiserver/*.log
ls /etc/kubernetes/manifests/                          # static pods
systemctl daemon-reload && systemctl restart kubelet   # after unit/drop-in changes
```

## Resources
```bash
k top nodes ; k top pods -A --sort-by=cpu ; k top pod P --containers
k describe node N | sed -n '/Allocated resources/,/Events/p'
k describe quota -n NS ; k describe limitrange -n NS
```
