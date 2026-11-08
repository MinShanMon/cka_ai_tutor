# Solution 05-04

```bash
k -n t04 get endpointslices                 # web-svc: no endpoints; api-svc: endpoints listed, but no port
k -n t04 get pods --show-labels             # labels are app=web, not app=webapp
```

**web-svc** has two bugs: the selector `app: webapp` and `targetPort: 8080`. nginx listens on 80.
```bash
k -n t04 patch svc web-svc --type=merge -p '{"spec":{"selector":{"app":"web","tier":"frontend"}}}'
k -n t04 patch svc web-svc --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
```

**api-svc**: `targetPort: http-api` names a port that doesn't exist. The container port is called `api`.
```bash
k -n t04 patch svc api-svc --type=json -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":"api"}]'
```

Check:
```bash
k -n t04 exec client -- wget -qO- -T3 http://web-svc | head -3
k -n t04 exec client -- wget -qO- -T3 http://api-svc:8080/hostname
```

The Service checklist: **selector matches pod labels → pods are Ready → targetPort matches containerPort (number or name) → the app listens on that port.**
