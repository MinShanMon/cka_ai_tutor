# Lab 02-09 · DaemonSet, Job, CronJob (15 min)

**Goal:** run one pod per node, run tasks to completion, and schedule them.
**Docs:** https://kubernetes.io/docs/concepts/workloads/controllers/daemonset/ · https://kubernetes.io/docs/concepts/workloads/controllers/job/ · https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/

## Task (namespace `w09`)
1. DaemonSet `node-agent` (busybox:1.37, `sleep 86400`, label `app=node-agent`) running on **every** node, control plane included.
2. Job `batch`: image busybox:1.37, command `sh -c 'echo $((6*7))'`, **5 completions**, **2 in parallel**, `backoffLimit: 2`, and the Job object auto-deleted **10 minutes** after it finishes.
3. CronJob `reporter`:
   - image busybox:1.37, command `date`
   - schedule **every 5 minutes**
   - keep **2** successful and **1** failed Job
   - never run two at once
4. Start a run of `reporter` **now**, as Job `reporter-manual`. It must complete.
