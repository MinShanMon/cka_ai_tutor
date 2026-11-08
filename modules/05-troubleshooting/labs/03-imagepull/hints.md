## Hint 1
Run `kubectl -n t03 get pods`, then `kubectl -n t03 describe pod <pod>`. The Events show the exact image string the kubelet tried to pull and the registry's error.

## Hint 2
- `frontend`: look carefully at the tag spelling.
- `backend`: look at the registry hostname. "no such host" means DNS failed for the registry name.
- `worker`: the STATUS column says `Init:ImagePullBackOff` or `Init:ErrImagePull`. The broken image is in the **init container**. Tag `1.37.9` doesn't exist.

## Hint 3
```bash
k -n t03 get pod -l app=worker -o jsonpath='{.items[0].status.initContainerStatuses[0].state.waiting.reason}' > ~/cka-answers/t03-reason.txt
k -n t03 set image deploy/frontend nginx=nginx:1.30-alpine
k -n t03 set image deploy/backend httpd=httpd:2.4-alpine
k -n t03 set image deploy/worker wait=busybox:1.37       # set image works for init containers too
```
