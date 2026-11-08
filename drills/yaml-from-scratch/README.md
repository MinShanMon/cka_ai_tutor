# YAML from scratch (target: 6 min)

These kinds have no `kubectl create` generator, or only a weak one. Write them from memory, or from the docs as in the exam, in namespace `yaml`.

1. NetworkPolicy `db-ingress`: pods `app=db` accept TCP 5432 only from pods `app=api` in the same namespace.
2. PersistentVolume `pv-y` (cluster-scoped): 1Gi, RWO, Retain, class `manual`, hostPath `/mnt/pv-y`.
3. PVC `pvc-y` in `yaml`: 500Mi, RWO, class `manual`, bound to `pv-y` by `volumeName`.
4. HPA `web` (autoscaling/v2) for Deployment `web`: 2–5 replicas, CPU 60%.
5. Ingress `tls-ing`: class `traefik`, host `secure.cka.test` → Service `web:80`, TLS with secret `web-tls`.

`setup.sh` creates the namespace and Deployment `web`. `check.sh` grades the result.
