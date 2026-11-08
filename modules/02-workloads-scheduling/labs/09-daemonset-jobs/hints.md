## Hint 1
There's no `kubectl create daemonset`. Generate a Deployment with `$do`, then change `kind` and delete `replicas` and `strategy`. Jobs and CronJobs have `kubectl create job` and `kubectl create cronjob`.

## Hint 2
- **Control plane:** add a toleration for `node-role.kubernetes.io/control-plane`.
- **Job fields:** `completions`, `parallelism`, `backoffLimit`, `ttlSecondsAfterFinished`.
- **CronJob fields:** `successfulJobsHistoryLimit`, `failedJobsHistoryLimit`, `concurrencyPolicy: Forbid`.

## Hint 3
```bash
k -n w09 create job batch --image=busybox:1.37 $do -- sh -c 'echo $((6*7))' > job.yaml
#   spec: completions: 5, parallelism: 2, backoffLimit: 2, ttlSecondsAfterFinished: 600
k -n w09 create cronjob reporter --image=busybox:1.37 --schedule='*/5 * * * *' $do -- date > cj.yaml
#   spec: successfulJobsHistoryLimit: 2, failedJobsHistoryLimit: 1, concurrencyPolicy: Forbid
k -n w09 create job reporter-manual --from=cronjob/reporter
```
