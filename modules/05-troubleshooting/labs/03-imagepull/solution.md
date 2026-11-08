# Solution 05-03

```bash
k -n t03 get pods
k -n t03 describe pod -l app=frontend | grep -E 'Failed|image'     # tag "1.30-alpnie" not found
k -n t03 describe pod -l app=backend  | grep -E 'Failed|image'     # dial tcp: lookup docker.i0: no such host
k -n t03 get pod -l app=worker -o jsonpath='{.items[0].status.initContainerStatuses[0].state.waiting.reason}'
```

The reason is `ImagePullBackOff` or `ErrImagePull`. The two alternate: ErrImagePull while a pull is being tried, ImagePullBackOff while the kubelet waits before the next try. Either is accepted.

```bash
k -n t03 get pod -l app=worker -o jsonpath='{.items[0].status.initContainerStatuses[0].state.waiting.reason}' > ~/cka-answers/t03-reason.txt
k -n t03 set image deploy/frontend nginx=nginx:1.30-alpine
k -n t03 set image deploy/backend httpd=httpd:2.4-alpine
k -n t03 set image deploy/worker wait=busybox:1.37
k -n t03 get pods
```

`kubectl set image` uses the format `<container-name>=<image>`. Get the container names with `k get deploy X -o jsonpath='{..containers[*].name} {..initContainers[*].name}'`.
