# Lab 03-01 · Pod connectivity and Service types (15 min)

**Goal:** create every Service type imperatively and know what each one gives you.
**Docs:** https://kubernetes.io/docs/concepts/services-networking/service/ · https://kubernetes.io/docs/concepts/services-networking/cluster-ip-allocation/

## Task (namespace `n01`)
Deployment `web` listens on port **8080**.

1. **Pod to pod:** from pod `client`, reach one `web` pod directly by its pod IP on port 8080, path `/hostname`. Write that pod's IP to `~/cka-answers/n01-podip.txt`.
2. ClusterIP Service `web-clusterip`: port **80** → target port 8080.
3. NodePort Service `web-nodeport`: port 80 → 8080, with the fixed nodePort **30180**.
4. LoadBalancer Service `web-lb`: port 8080 → 8080. Write the **nodePort** Kubernetes assigned to it to `~/cka-answers/n01-lb-nodeport.txt`.
5. ExternalName Service `docs` pointing to `kubernetes.io`.
6. Check that `http://<any-node-InternalIP>:30180/hostname` answers from pod `client`.
