# Lab 05-07 · Monitor resources: metrics-server and kubectl top (12 min)

**Goal:** get the resource metrics pipeline working, then answer usage questions with `kubectl top`.
**Docs:** https://kubernetes.io/docs/tasks/debug/debug-cluster/resource-metrics-pipeline/ · https://kubernetes.io/docs/reference/kubectl/generated/kubectl_top/

## Task
1. `kubectl top nodes` fails. Fix metrics-server in `kube-system` so that it works. Don't reinstall it.
2. Find the pod in namespace `t07` that uses the most CPU. Write **only its name** to `~/cka-answers/t07-top-pod.txt`.
3. Pod `t07/duo` has two containers. Write the name of the container using the most memory to `~/cka-answers/t07-container.txt`.
4. Save the output of `kubectl top nodes`, sorted by CPU, to `~/cka-answers/t07-nodes.txt`.

Metrics can take about 60 seconds to appear after metrics-server becomes Ready.
