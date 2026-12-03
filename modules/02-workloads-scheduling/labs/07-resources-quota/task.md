# Lab 02-07 · Requests/limits, LimitRange, ResourceQuota (15 min)

**Goal:** set per-container defaults and bounds, cap a namespace, and read the QoS class that results.
**Docs:** https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/ · https://kubernetes.io/docs/concepts/policy/limit-range/ · https://kubernetes.io/docs/concepts/policy/resource-quotas/ · https://kubernetes.io/docs/concepts/workloads/pods/pod-qos/

## Task (namespace `w07`)
1. ResourceQuota `team-quota`: `requests.cpu=2`, `requests.memory=2Gi`, `limits.cpu=4`, `limits.memory=4Gi`, `pods=10`.
2. LimitRange `container-limits` for type Container:
   - default **limit** `cpu: 500m`, `memory: 256Mi`
   - default **request** `cpu: 100m`, `memory: 128Mi`
   - **max** `cpu: 1`, `memory: 1Gi`
3. Deployment `app` (nginx:1.30-alpine, 2 replicas) with requests `cpu: 200m, memory: 128Mi` and limits `cpu: 400m, memory: 256Mi`.
4. Pod `defaults` (busybox:1.37, `sleep 3600`) with **no** resources section. Look at what it receives.
5. Pod `guaranteed` (busybox:1.37, `sleep 3600`) in QoS class **Guaranteed**, using `cpu: 100m`, `memory: 64Mi`.
6. Try to create Pod `huge` (busybox:1.37, `sleep 3600`) with requests **and** limits `cpu: 2`. It must be rejected. Read the error and write which policy rejected the pod, `LimitRange` or `ResourceQuota` (one word), to `~/cka-answers/w07-rejected-by.txt`.
7. Write the **used** `requests.cpu` of ResourceQuota `team-quota` after steps 3–5 to `~/cka-answers/w07-used-cpu.txt`, exactly as `kubectl describe quota` shows it.
