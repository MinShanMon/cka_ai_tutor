# kubectl speed drill (target: 8 min, then 6)

Work in namespace `drill`. **Imperative commands only.** No editor, except where an item needs one.

1. Pod `p1`, image `nginx:1.30-alpine`, label `tier=web`.
2. Deployment `d1`, image `httpd:2.4-alpine`, 3 replicas.
3. Expose `d1` as Service `d1-svc` on port 8080 → target port 80.
4. ConfigMap `c1` with `color=blue` and `size=xl`.
5. Secret `s1` with `pass=hunter2`.
6. Job `j1`, image `busybox:1.37`, command `echo done`.
7. CronJob `cj1`, image `busybox:1.37`, schedule `0 * * * *`, command `date`.
8. ServiceAccount `sa1`, and make Deployment `d1` use it.
9. Role `r1` that may `get` and `list` `configmaps`. RoleBinding `rb1` binding it to `sa1`.
10. Scale `d1` to 5 replicas.
11. Set the image of `d1` to `httpd:2.4.69-alpine`.
12. Add the label `env=drill` to pod `p1` (keep `tier=web`).
13. Set requests `cpu=50m,memory=32Mi` on `d1`.
14. Write the IP of pod `p1` to `~/cka-answers/drill-p1-ip.txt`, using jsonpath.
15. Write the names of all pods in `drill`, sorted by creation time, to `~/cka-answers/drill-pods.txt` (one per line).

Answers are in [answers.md](answers.md).
