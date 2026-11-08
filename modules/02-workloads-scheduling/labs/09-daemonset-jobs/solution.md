# Solution 02-09

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: node-agent, namespace: w09}
spec:
  selector: {matchLabels: {app: node-agent}}
  template:
    metadata: {labels: {app: node-agent}}
    spec:
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: agent, image: busybox:1.37, command: [sleep, "86400"]}]
---
apiVersion: batch/v1
kind: Job
metadata: {name: batch, namespace: w09}
spec:
  completions: 5
  parallelism: 2
  backoffLimit: 2
  ttlSecondsAfterFinished: 600
  template:
    spec:
      restartPolicy: Never
      containers: [{name: batch, image: busybox:1.37, command: ["sh","-c","echo $((6*7))"]}]
---
apiVersion: batch/v1
kind: CronJob
metadata: {name: reporter, namespace: w09}
spec:
  schedule: "*/5 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 2
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers: [{name: reporter, image: busybox:1.37, command: [date]}]
```
```bash
k apply -f w09.yaml
k -n w09 create job reporter-manual --from=cronjob/reporter
k -n w09 get ds,job,cronjob,pods
k -n w09 logs job/batch                 # 42
```

Remember: Job pods need `restartPolicy` set to `Never` or `OnFailure`. `Always` is rejected.
