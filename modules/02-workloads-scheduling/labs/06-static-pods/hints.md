## Hint 1
`ssh <node>`, then `sudo grep staticPodPath /var/lib/kubelet/config.yaml`. You can write the manifest on your kubectl machine with `kubectl run ... $do` and copy it over, or type it on the node directly.

## Hint 2
The mirror pod is named `<pod-name>-<node-name>`. Deleting it only deletes the API object. The kubelet recreates it from the file within seconds, because the **file** is the source of truth.

## Hint 3
```bash
k run static-web --image=nginx:1.30-alpine --labels=cka-tutor=w06 --port=80 $do > static-web.yaml
ssh <node>; sudo -i
cat > /etc/kubernetes/manifests/static-web.yaml   # paste, then Ctrl-D
exit; exit
k get pods -o wide | grep static-web
```
