# Workloads & Scheduling quiz

1. Roll a Deployment back to revision 2. What's the command?
   <details><summary>Answer</summary>`kubectl rollout undo deploy/web --to-revision=2`</details>
2. How do you make a rolling update never drop below the desired replica count?
   <details><summary>Answer</summary>Set `maxUnavailable: 0`, with `maxSurge` ≥ 1.</details>
3. Where does the CHANGE-CAUSE column in `rollout history` come from?
   <details><summary>Answer</summary>The `kubernetes.io/change-cause` annotation on the Deployment, which is copied to the ReplicaSet.</details>
4. Does a pod see a changed ConfigMap value that it consumes as an env var?
   <details><summary>Answer</summary>No. Env vars are read only at container start. Mounted volumes update after about a minute, except `subPath` mounts, which never update.</details>
5. A slow-starting app gets killed by its liveness probe. What's the right fix?
   <details><summary>Answer</summary>Add a `startupProbe` with enough `failureThreshold × periodSeconds` to cover the start time. Don't just remove the liveness probe.</details>
6. A pod tolerates `dedicated=gpu:NoSchedule`. Will it run on the GPU node?
   <details><summary>Answer</summary>Not necessarily. A toleration only allows it. Add a nodeSelector or node affinity to pull it there.</details>
7. What's the difference between `NoSchedule`, `PreferNoSchedule` and `NoExecute`?
   <details><summary>Answer</summary>NoSchedule blocks new pods. PreferNoSchedule is a soft avoid. NoExecute blocks new pods and evicts running ones that don't tolerate it (optionally after `tolerationSeconds`).</details>
8. How do you create a static pod, and how does it show up in the API?
   <details><summary>Answer</summary>Put a manifest in the kubelet's `staticPodPath` (default `/etc/kubernetes/manifests`). It appears as a mirror pod `<name>-<nodename>`. Deleting the mirror pod doesn't stop it.</details>
9. A LimitRange has `max.cpu: 1`. What happens to a pod requesting 2 CPUs?
   <details><summary>Answer</summary>Admission rejects it (Forbidden). LimitRange is validated when the pod is created.</details>
10. Which QoS class does a pod get with requests=limits for CPU and memory?
    <details><summary>Answer</summary>Guaranteed.</details>
11. What does an HPA need to scale on CPU?
    <details><summary>Answer</summary>A working metrics-server, and CPU **requests** on the target pods. Utilisation is measured as a percentage of the request.</details>
12. How do you start a CronJob's job right now?
    <details><summary>Answer</summary>`kubectl create job <name> --from=cronjob/<cronjob>`</details>
13. A Job has `completions: 5` and `parallelism: 2`. How many pods run at once?
    <details><summary>Answer</summary>Up to 2 at a time, until 5 have succeeded.</details>
14. How do you make a DaemonSet also run on control-plane nodes?
    <details><summary>Answer</summary>Add a toleration for `node-role.kubernetes.io/control-plane:NoSchedule`.</details>
15. What does `globalDefault: true` on a PriorityClass do?
    <details><summary>Answer</summary>Pods without a `priorityClassName` get that class's value. Only one PriorityClass can be the global default.</details>
