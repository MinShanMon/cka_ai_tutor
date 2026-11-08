# Lab 05-10 · Troubleshoot: node NotReady (15 min) · DESTRUCTIVE

**Goal:** go from a `NotReady` node to a root cause on the node itself, and make the fix survive a reboot.
**Docs:** https://kubernetes.io/docs/tasks/debug/debug-cluster/ · https://kubernetes.io/docs/concepts/architecture/nodes/#condition

## Task
One worker node is `NotReady`. Pod `t10/pinned` is bound to it and isn't running.

1. Make the node `Ready` again.
2. Make sure every service you fixed **starts automatically at boot**.
3. Pod `t10/pinned` must be `Running`.

You'll need to `ssh` to the node (exam style). In the local Mac lab you can also use `multipass shell <node>`.
Stuck? Run `reset-lab.sh 05 10`.
