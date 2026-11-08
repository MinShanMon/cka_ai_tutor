# kubectl speed: answers

```bash
alias k=kubectl; export do="--dry-run=client -o yaml"; n="-n drill"
k $n run p1 --image=nginx:1.30-alpine -l tier=web
k $n create deploy d1 --image=httpd:2.4-alpine --replicas=3
k $n expose deploy d1 --name=d1-svc --port=8080 --target-port=80
k $n create cm c1 --from-literal=color=blue --from-literal=size=xl
k $n create secret generic s1 --from-literal=pass=hunter2
k $n create job j1 --image=busybox:1.37 -- echo done
k $n create cronjob cj1 --image=busybox:1.37 --schedule='0 * * * *' -- date
k $n create sa sa1 && k $n set serviceaccount deploy d1 sa1
k $n create role r1 --verb=get,list --resource=configmaps && k $n create rolebinding rb1 --role=r1 --serviceaccount=drill:sa1
k $n scale deploy d1 --replicas=5
k $n set image deploy/d1 httpd=httpd:2.4.69-alpine
k $n label pod p1 env=drill
k $n set resources deploy d1 --requests=cpu=50m,memory=32Mi
k $n get pod p1 -o jsonpath='{.status.podIP}' > ~/cka-answers/drill-p1-ip.txt
k $n get pods --sort-by=.metadata.creationTimestamp -o custom-columns=N:.metadata.name --no-headers > ~/cka-answers/drill-pods.txt
```
