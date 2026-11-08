# Lab 05-04 · Troubleshoot: Service with no endpoints (12 min)

**Goal:** follow the path Service → selector → EndpointSlice → targetPort → container port.
**Docs:** https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/

## Task (namespace `t04`)
Both Deployments are healthy, but their Services don't work. From the pod `client`, these must succeed:

```bash
kubectl -n t04 exec client -- wget -qO- -T3 http://web-svc
kubectl -n t04 exec client -- wget -qO- -T3 http://api-svc:8080/hostname
```

**Rules:** do not modify the Deployments. Fix only the Services, and keep their names and `port` values.
