helm pull oci://cr.yandex/yc-marketplace/yandex-cloud/cert-manager-webhook-yandex/cert-manager-webhook-yandex --version 1.0.9 --untar -d /tmp
helm install cert-manager-webhook-yandex /tmp/cert-manager-webhook-yandex \
  --namespace cert-manager-dns-space \
  --create-namespace \
  --set-file config.auth.json=authorized_key.json \
  --set config.email='danildeis100@mail.ru' \
  --set config.folder_id='b1garbp8efaa4106t438' \
  --set config.server='https://acme-v02.api.letsencrypt.org/directory' \
  --kubeconfig /etc/rancher/k3s/k3s.yaml

kubectl apply -n cert-manager-dns-space -f cartificate.yml
