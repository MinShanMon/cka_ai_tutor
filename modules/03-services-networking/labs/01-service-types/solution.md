# Solution 03-01

```bash
IP=$(k -n n01 get pod -l app=web -o jsonpath='{.items[0].status.podIP}')
k -n n01 exec client -- wget -qO- -T2 http://$IP:8080/hostname
echo $IP > ~/cka-answers/n01-podip.txt

k -n n01 expose deploy web --name=web-clusterip --port=80 --target-port=8080
k -n n01 expose deploy web --name=web-nodeport --type=NodePort --port=80 --target-port=8080 $do > np.yaml
#   add under ports[0]:  nodePort: 30180
k apply -f np.yaml
k -n n01 expose deploy web --name=web-lb --type=LoadBalancer --port=8080 --target-port=8080
k -n n01 get svc web-lb                    # EXTERNAL-IP <pending>; still has a nodePort
k -n n01 get svc web-lb -o jsonpath='{.spec.ports[0].nodePort}' > ~/cka-answers/n01-lb-nodeport.txt
k -n n01 create service externalname docs --external-name=kubernetes.io

NODE=$(k get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
k -n n01 exec client -- wget -qO- -T2 http://$NODE:30180/hostname
k -n n01 exec client -- wget -qO- -T2 http://web-clusterip/hostname
```

Each type builds on the previous one: LoadBalancer ⊃ NodePort ⊃ ClusterIP. ExternalName stands apart: it only creates a DNS CNAME.
