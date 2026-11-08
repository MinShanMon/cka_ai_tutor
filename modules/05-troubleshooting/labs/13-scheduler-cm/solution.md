# Solution 05-13

```bash
k -n t13 get deploy,rs,pods            # deploy 0/2, no rs  -> controller-manager
k -n kube-system get pods | grep -E 'scheduler|controller'
k -n kube-system logs kube-scheduler-<cp> | tail -2       # stat /etc/kubernetes/scheduler.config: no such file
k -n kube-system describe pod kube-controller-manager-<cp> | grep -A2 -i 'error\|reason'  # exec "kube-controller-manger": not found
ssh <cp>; sudo -i
vim /etc/kubernetes/manifests/kube-scheduler.yaml           # --kubeconfig=/etc/kubernetes/scheduler.conf
vim /etc/kubernetes/manifests/kube-controller-manager.yaml  # - kube-controller-manager
exit; exit
k -n kube-system get pods -w
k -n t13 get deploy web
echo kube-controller-manager > ~/cka-answers/t13-component.txt
```

| Symptom | Component |
|---|---|
| Deployment without a ReplicaSet, ReplicaSet without pods, Service without endpoints, no garbage collection | kube-controller-manager |
| Pods stay Pending with no FailedScheduling events | kube-scheduler |
| All kubectl requests fail | kube-apiserver, or etcd behind it |
