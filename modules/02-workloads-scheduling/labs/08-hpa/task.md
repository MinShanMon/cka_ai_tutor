# Lab 02-08 · HorizontalPodAutoscaler (15 min)

**Goal:** autoscale on CPU, tune how fast it scales down, and resize a pod in place.
**Docs:** https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/ · https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale-walkthrough/ · https://kubernetes.io/docs/tasks/configure-pod-container/resize-container-resources/

## Task (namespace `w08`)
1. Create an HPA named `burner` for Deployment `burner`: min **1**, max **4** replicas, target **50%** average CPU utilisation. Within about 2 minutes it must scale above 1 replica.
2. Create an `autoscaling/v2` HPA named `web` for Deployment `web`:
   - min 2, max 6
   - CPU target 70%
   - a **scale-down stabilization window of 30 seconds**

   `web` has no CPU request yet. Add `cpu: 100m` so the HPA can compute a utilisation.
3. Pod `resizable` has `requests.cpu: 100m`. Change it to **150m in place**, without recreating or restarting the pod. Needs Kubernetes v1.33+.
