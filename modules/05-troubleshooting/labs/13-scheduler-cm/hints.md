## Hint 1
Match the symptom to the component:
- The Deployment exists but has **no ReplicaSet** → the controller-manager isn't working.
- Pods are **Pending with no events at all** → no scheduler is running.

Run `kubectl -n kube-system get pods`, and look at the RESTARTS and STATUS of the scheduler and controller-manager.

## Hint 2
- `kubectl -n kube-system logs kube-scheduler-<cp>` shows a missing kubeconfig file.
- `kubectl -n kube-system describe pod kube-controller-manager-<cp>` shows `executable file not found`. Look closely at the command.

On the node, `crictl ps -a` shows the same information.

## Hint 3
On the control-plane node, in `/etc/kubernetes/manifests/`:
- `kube-scheduler.yaml`: `--kubeconfig=/etc/kubernetes/scheduler.conf`
- `kube-controller-manager.yaml`: `command:` should start with `- kube-controller-manager`

Then `echo kube-controller-manager > ~/cka-answers/t13-component.txt`.
