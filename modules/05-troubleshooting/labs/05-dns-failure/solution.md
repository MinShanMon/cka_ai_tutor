# Solution 05-05

```bash
k -n t05 exec client -- nslookup kubernetes.default        # times out
k -n t05 exec client -- cat /etc/resolv.conf               # nameserver = kube-dns ClusterIP
k -n kube-system get svc kube-dns -o yaml | grep -A3 ports  # targetPort 5353  <-- 1
k -n kube-system get cm coredns -o yaml | grep kubernetes   # cluster.lokal    <-- 2
k -n t05 get deploy app -o yaml | grep -A4 dnsPolicy        # None + 9.9.9.9   <-- 3
```

1. **kube-dns targetPort.** CoreDNS listens on 53.
   ```bash
   k -n kube-system edit svc kube-dns          # dns + dns-tcp: targetPort: 53
   ```
2. **Corefile zone.** Fix the zone, then restart so you don't wait for the reload plugin.
   ```bash
   k -n kube-system edit cm coredns            # kubernetes cluster.local in-addr.arpa ip6.arpa
   k -n kube-system rollout restart deploy coredns
   ```
3. **App dnsPolicy.**
   ```bash
   k -n t05 patch deploy app --type=json -p='[{"op":"replace","path":"/spec/template/spec/dnsPolicy","value":"ClusterFirst"},{"op":"remove","path":"/spec/template/spec/dnsConfig"}]'
   ```

Things to remember:
- `dnsPolicy: ClusterFirst` is the default and uses CoreDNS.
- `Default` uses the **node's** resolv.conf, which is not the default, despite the name.
- `None` requires `dnsConfig`.
