# Lab 03-03 · CoreDNS configuration (15 min)

**Goal:** change cluster DNS safely by editing the Corefile, and know the DNS names Kubernetes creates.
**Docs:** https://kubernetes.io/docs/tasks/administer-cluster/dns-custom-nameservers/ · https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/ · https://coredns.io/plugins/hosts/ · https://coredns.io/plugins/rewrite/

## Task
1. Make `registry.cka.local` resolve to `10.10.10.10` for every pod in the cluster. Use the CoreDNS `hosts` plugin, and keep normal resolution working (`fallthrough`).
2. Make `api.internal` resolve to whatever `web.n03.svc.cluster.local` resolves to. Use the `rewrite` plugin.
3. Create pod `dns-tuned` in `n03` (image `busybox:1.37`, command `sleep 3600`) with the DNS option `ndots: 2`, keeping the cluster DNS policy.
4. Write to `~/cka-answers/`:
   - `n03-svc-fqdn.txt`: the FQDN of Service `web` in `n03`
   - `n03-pod-a.txt`: the DNS A-record name of pod `client` in `n03`, built from its IP (the `a-b-c-d.<ns>.pod...` form)

Don't break existing resolution: `nslookup kubernetes.default` must still work.
