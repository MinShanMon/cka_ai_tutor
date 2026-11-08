## Hint 1
- `kubeadm token create --help` shows `--ttl` and `--description`.
- The docs page for `kubeadm join` has a section that computes the CA public key hash with `openssl` from `/etc/kubernetes/pki/ca.crt`.

## Hint 2
```bash
openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //'
```
The join command is `kubeadm join <cp-ip>:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hex>`. Find the API endpoint with `kubectl cluster-info`.

## Hint 3
```bash
# on the control plane, as root
TOKEN=$(kubeadm token create --ttl 2h --description cka-lab)
HASH=sha256:$(openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed 's/^.* //')
echo kubeadm join <cp-ip>:6443 --token $TOKEN --discovery-token-ca-cert-hash $HASH
# on the worker, as root: run that command
k label node <node> cka/rejoined=true
```
