## Hint 1
`kubectl explain pod.spec.containers.startupProbe` shows the fields: `httpGet`, `tcpSocket`, `exec`, `grpc`, `periodSeconds`, `failureThreshold`, `initialDelaySeconds`. The allowed start-up time is `failureThreshold × periodSeconds`.

## Hint 2
- A startup probe disables liveness and readiness checks until it succeeds once. That's exactly what `slow` needs.
- "Restart only on failure" is `restartPolicy: OnFailure`. The default for pods is `Always`.

## Hint 3
```yaml
# web container
readinessProbe: {httpGet: {path: /, port: 80}, periodSeconds: 5}
livenessProbe: {tcpSocket: {port: 80}, periodSeconds: 10}
# slow container (add)
startupProbe: {tcpSocket: {port: 8080}, periodSeconds: 2, failureThreshold: 30}
```
```bash
k -n w03 run once --image=busybox:1.37 --restart=OnFailure -- sh -c 'exit 1'
```
