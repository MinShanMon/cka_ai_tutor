# Solution 02-03

```bash
k -n w03 patch deploy web --type=json -p='[
 {"op":"add","path":"/spec/template/spec/containers/0/readinessProbe","value":{"httpGet":{"path":"/","port":80},"periodSeconds":5}},
 {"op":"add","path":"/spec/template/spec/containers/0/livenessProbe","value":{"tcpSocket":{"port":80},"periodSeconds":10}}]'
k -n w03 patch deploy slow --type=json -p='[
 {"op":"add","path":"/spec/template/spec/containers/0/startupProbe","value":{"tcpSocket":{"port":8080},"periodSeconds":2,"failureThreshold":30}}]'
k -n w03 run once --image=busybox:1.37 --restart=OnFailure -- sh -c 'exit 1'
k -n w03 get pods -w
k -n w03 delete pod -l app=web --wait=false | head -1; k -n w03 get pods
```

Which probe for which job:

| Probe | Use it to answer |
|---|---|
| startup | Is it still booting? |
| liveness | Is it hung, so a restart helps? |
| readiness | Can it take traffic right now? |

Getting liveness wrong causes restart storms, which is why this lab keeps it and adds a startup probe instead.
