## Hint 1
Run `kubectl -n kube-system edit cm coredns`. Plugins go inside the `.:53 { ... }` server block. The `reload` plugin applies changes within about 30–60 seconds; `kubectl -n kube-system rollout restart deploy coredns` applies them straight away. Test with `kubectl -n n03 exec client -- nslookup <name>`.

## Hint 2
```
hosts {
   10.10.10.10 registry.cka.local
   fallthrough
}
rewrite name api.internal web.n03.svc.cluster.local
```
Put them **before** the `kubernetes` line. For the pod, use `dnsConfig: {options: [{name: ndots, value: "2"}]}`.

## Hint 3
- Service FQDN: `<svc>.<ns>.svc.cluster.local`.
- Pod A-record: replace the dots in the pod IP with dashes, giving `<a-b-c-d>.<ns>.pod.cluster.local`.
```bash
IP=$(k -n n03 get pod client -o jsonpath='{.status.podIP}')
echo "$(echo $IP | tr . -).n03.pod.cluster.local" > ~/cka-answers/n03-pod-a.txt
```
