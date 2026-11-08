# Solution 04-03

```yaml
apiVersion: v1
kind: Pod
metadata: {name: shared, namespace: s03}
spec:
  volumes: [{name: cache, emptyDir: {medium: Memory, sizeLimit: 64Mi}}]
  containers:
  - {name: writer, image: busybox:1.37, command: ["sh","-c","while true; do date >> /cache/log; sleep 2; done"], volumeMounts: [{name: cache, mountPath: /cache}]}
  - {name: reader, image: busybox:1.37, command: ["sh","-c","tail -F /cache/log"], volumeMounts: [{name: cache, mountPath: /cache}]}
---
apiVersion: v1
kind: Pod
metadata: {name: bundle, namespace: s03, labels: {tier: backend}}
spec:
  containers: [{name: c, image: busybox:1.37, command: [sleep, "3600"], volumeMounts: [{name: b, mountPath: /etc/bundle}]}]
  volumes:
  - name: b
    projected:
      sources:
      - configMap: {name: cfg, items: [{key: app.conf, path: app.conf}]}
      - secret: {name: sec, items: [{key: token, path: token}]}
      - downwardAPI: {items: [{path: labels, fieldRef: {fieldPath: metadata.labels}}]}
```
```bash
k apply -f s03.yaml
k -n s03 logs shared -c reader | tail -2
k -n s03 exec bundle -- ls /etc/bundle            # app.conf labels token
k patch sc growable -p '{"allowVolumeExpansion":true}'
k -n s03 patch pvc grow -p '{"spec":{"resources":{"requests":{"storage":"200Mi"}}}}'
k -n s03 describe pvc grow
```

What the expansion does here: the API accepts the new size once the class allows expansion. Whether the volume **actually** grows depends on the driver; you'd see it in `status.capacity` and the `FileSystemResizePending` condition. CSI drivers with the resizer sidecar grow it. local-path (hostPath) has no real size limit, so nothing physical changes.
