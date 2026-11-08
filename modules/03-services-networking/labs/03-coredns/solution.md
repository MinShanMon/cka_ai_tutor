# Solution 03-03

```bash
k -n kube-system edit cm coredns
```
Add inside `.:53 {` after `ready`:
```
        hosts {
           10.10.10.10 registry.cka.local
           fallthrough
        }
        rewrite name api.internal web.n03.svc.cluster.local
```
```bash
k -n kube-system rollout restart deploy coredns
k -n n03 exec client -- nslookup registry.cka.local       # 10.10.10.10
k -n n03 exec client -- nslookup api.internal             # ClusterIP of web
k -n n03 exec client -- nslookup kubernetes.default       # still OK

cat <<YAML | k apply -f -
apiVersion: v1
kind: Pod
metadata: {name: dns-tuned, namespace: n03}
spec:
  dnsConfig: {options: [{name: ndots, value: "2"}]}
  containers: [{name: c, image: busybox:1.37, command: [sleep, "3600"]}]
YAML
k -n n03 exec dns-tuned -- cat /etc/resolv.conf            # options ndots:2

echo web.n03.svc.cluster.local > ~/cka-answers/n03-svc-fqdn.txt
IP=$(k -n n03 get pod client -o jsonpath='{.status.podIP}')
echo "$(echo $IP | tr . -).n03.pod.cluster.local" > ~/cka-answers/n03-pod-a.txt
```

`ndots` sets how many dots a name needs before it's tried as absolute. The default is 5, so `api.example.com` first walks every search domain. Lowering it cuts DNS lookups.
