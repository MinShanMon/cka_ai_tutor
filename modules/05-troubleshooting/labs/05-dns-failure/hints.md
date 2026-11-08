## Hint 1
Work from the pod outward:
1. `kubectl -n t05 exec client -- cat /etc/resolv.conf`. Which nameserver IP does the pod use?
2. `kubectl -n kube-system get svc kube-dns -o wide` and `kubectl -n kube-system get endpointslices -l k8s-app=kube-dns`. Do the ports line up?
3. `kubectl -n kube-system get pods -l k8s-app=kube-dns` and `kubectl -n kube-system logs -l k8s-app=kube-dns`.
4. `kubectl -n kube-system get cm coredns -o yaml`. Read the Corefile.

## Hint 2
- The `kube-dns` Service sends port 53 to `targetPort: 5353`, but CoreDNS listens on 53.
- The Corefile's `kubernetes` plugin serves the zone `cluster.lokal`, not `cluster.local`.
- `app` has `dnsPolicy: None` with an external nameserver, so it never asks CoreDNS.

## Hint 3
```bash
k -n kube-system edit svc kube-dns                # targetPort: 53 for dns and dns-tcp
k -n kube-system edit cm coredns                  # kubernetes cluster.local in-addr.arpa ip6.arpa {
k -n kube-system rollout restart deploy coredns   # or wait ~1 min for the reload plugin
k -n t05 edit deploy app                          # dnsPolicy: ClusterFirst and remove dnsConfig
```
