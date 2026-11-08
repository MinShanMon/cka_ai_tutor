# Solution 02-06

```bash
N=$(cat ~/.cka-tutor/session/w06-node)
k run static-web --image=nginx:1.30-alpine --labels=cka-tutor=w06 --port=80 $do > static-web.yaml
ssh $N; sudo -i
grep staticPodPath /var/lib/kubelet/config.yaml          # /etc/kubernetes/manifests
cat > /etc/kubernetes/manifests/static-web.yaml          # paste the YAML
exit; exit
echo /etc/kubernetes/manifests > ~/cka-answers/w06-path.txt
k get pods -o wide                                        # static-web-<node>
echo static-web-$N > ~/cka-answers/w06-mirror.txt
k delete pod static-web-$N ; k get pods                   # it comes right back
```

To actually stop a static pod, **remove the file** from the node. Static pods can't use ServiceAccounts, ConfigMaps or Secrets, because the kubelet runs them without the API server.
