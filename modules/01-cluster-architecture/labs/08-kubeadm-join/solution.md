# Solution 01-08

```bash
ssh <cp>; sudo -i
kubeadm token create --ttl 2h --description cka-lab          # prints the token
kubeadm token list                                            # TTL ~1h59m, DESCRIPTION cka-lab
openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt \
  | openssl rsa -pubin -outform der 2>/dev/null \
  | openssl dgst -sha256 -hex | sed 's/^.* //'               # <hex>
exit; exit
echo "sha256:<hex>" > ~/cka-answers/c08-ca-hash.txt
k cluster-info                                                # https://<cp-ip>:6443

ssh <worker>; sudo -i
kubeadm join <cp-ip>:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hex>
exit; exit
k get nodes -w
k label node <worker> cka/rejoined=true
```

What each part of the join does:
- The **token** authenticates the new kubelet (TLS bootstrap).
- The **CA hash** lets the node check that it's talking to the right cluster. It pins the CA's public key.
- `kubeadm token create --print-join-command` builds the whole command, but you should be able to put it together yourself.
