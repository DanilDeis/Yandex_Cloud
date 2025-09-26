# Part 1. Развертывание собственного кластера k3s

## 1. Получить набор виртуальных машин для кластера.

Для реализации данного задания, я использовал на начальном этапе провайдер SmartApe. Не было желание платить за облпчгый провайдер, искал те облака, которые предоставляют бесплатные пробные периоды. SmartApe предоставляет 14 дней бесплатно(VPS), с возможностью продления. На начальном этапе не было проблем с использованием, но когда дело дошло до выписывания сертификата для доменного имени, SmartApe не предоставляет возможности управления DNS с помощью api, поэтому пришлось идти к более известному провайдеру облачных решений -  YandexCloud, где предоставляется грант в размере 4000 р., если ты создаешь свой платежный акаунт. Хотелось бы уточнить, что мной было куплено доменное имя - **astra-kuber.ru** для использования его в проекте.  

![Chapter I](./image/1.jpeg)
Личный кабинет по настройке DNS.

Изначально доменное имя было настроено через SmartApe, далее я перенес его на YandexCloud.
Итак, когда я "обжегся" об мало  известного сервера, я перешел туда, где консоль управления серверами самая понятная и удобная.(хотя это утверждение оспариваемо). Встал вопрос как мы получим машины для работы нашего кластера k3s. Первую виртуальную машину я оформил через консоль Yandex. В дальнейшем я использовал эту машину как ControlPlane(менеджер) для кластера кубернетеса. Какие же показатели этой машины: 

![Chapter I](./image/2.jpeg)
Показатели машины manager и стоимости.

В дальнейшем встал вопрос, не буду же я, если мне понадобится множество машин, все делать это вручную. Для автоматизации выделения виртуальных машин в облаке можно использовать Terraform, благо у Yandex очень хорошая документация для этого.
Давайте поэтапно пройдем, что нужно чтоб создать, как у нас в задании, 3 машины(1 я создал уже вручную, поэтому 2):
1. Сначало нужно установить Terraform локально `brew install terraform`

2. Зайти в Yandex cloud и создать ключ и скачать файл [json.](./terraform/authorized_key.json)
 - Найдите в поиске слева **"Identity and Access Management/Сервисные аккаунты"**
 - Выберите существующий сервисный аккаунт или создайте новый, нажав кнопку **Создать сервисный аккаунт**. Укажите имя и описание, затем сохраните.
 - Откройте выбранный сервисный аккаунт.
 - Перейдите во вкладку Ключи. 
 - Нажмите кнопку Создать ключ → выберите алгоритм шифрования (обычно RSA_2048).
 - Ключ будет автоматически создан и скачан в виде JSON-файла (например, key.json).
 - Очень важно сохранить этот файл в надежном месте, так как повторно скачать его нельзя.
Этот JSON-файл используется для аутентификации в API Yandex Cloud и в Terraform или CLI.

3. Описание провайдера(Яндекс) https://registry.terraform.io/providers/yandex-cloud/yandex/latest. Мой готовый [файл](./terraform/default.tf) для подключения к облаку терраформ, все данные для этого файла я взял из консоли Яндекса. 

4. `terraform plan` — способ проверить успешное подключение Terraform к Яндекс.Облаку

![Chapter I](./image/3.png)
Если мы видим этот вывод - значит Terraform присоеденился к облаку.

5. Далее идем на страницу https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/storage_bucket и берем [код](./terraform/main.tf).
Данный код:
- Создаётся отдельный сервисный аккаунт с нужными правами.
- Формируются ключи доступа для доступа к Object Storage по протоколам S3.
- Создаётся бакет, авторизация для которого идёт от имени сервисного аккаунта через созданные ключи доступа.

6. После того как создан этот код нужно  сделать `terraform apply`, для принятия этого манифеста Terraform.

7. Используем документацию Яндекс клоуд https://yandex.cloud/ru/docs/tutorials/infrastructure/coi-with-terraform для создания отдельных машин. Из документации берем [код](./terraform/example.tf). Этот код создает 2 машины с определенными резурсами. 

![Chapter I](./image/4.jpeg)
Машины созданные через Terraform.

## 2. Установить k3s на всех трех машинах. При установке не использовать стандартный Ingress Controller при помощи флага `--disable=traefik`.

Для этого задания я установил Ansible, создав файлы [host.ini](./ansible_control/host.ini) - ip  всех машин и данные для подлючения к ним,  [k3s.yml](./ansible_control/k3s.yml) - файл где у нас идет установка k3s. Так как до этого я пытался сделать с nginx отключеным и потом уже подключить его как LoadBalancer, я решил что в этот раз я попробую сначала сделать со стандартным Traefik, а потом уже переключиться на Nginx.

![Chapter I](./image/5.jpeg)
Установленный k3s на всех трех машинах.

## 3. Выполнить подключение узлов к кластеру, используя команду `k3s server` и флаги `--token` и `--server` для рабочих узлов и мастера соответственно. Когда k3s установлен, можно использовать переменную окружения `NODE_TOKEN`.

Данный функционал реализован сразу в файле [k3s.yml](./ansible_control/k3s.yml).
Для того чтоб посмотреть, что все 3 машины подключены к менеджеру(ControlPlane) машине, использую команду `kubectl get nodes` на машине где k3s установлена как менеджер.

![Chapter I](./image/6.jpeg)
Показ, что все ноды объеденены в единый кластер k3s.

## 5. Получить доменное имя и сконфигурировать внутри кластера утилиту `cert-manager`, которая должна генерировать wildcard-сертификат для полученного домена.

4 задание с Nginx я пока пропустил и приступил к заданию с cert-manager  и генерацию wildcard-сертификат для полученного домена в задании №1. Немного сухой теории, что нужно для получения  wildcard-сертификат для полученного домена.
 - Нужно воспользоваться документацией YandexCloud (https://yandex.cloud/ru/docs/tutorials/infrastructure-management/cert-manager-webhook), где говорится что `cert-manager` - это утилита Кubernetes для автоматического прохождения проверок на права на домен и после этого выдачи сертификата, который защищает веб-сервисы шифрованием.
 - В документации опускаемся до пункта где устанавливается `cert-manager` через Helm, устанавливаем его на сервере, где у нас менеджер.


 ![Chapter I](./image/7.jpeg)
Helm версия.

После этого используем команду:

```
helm pull oci://cr.yandex/yc-marketplace/yandex-cloud/cert-manager-webhook-yandex/cert-manager-webhook-yandex --version 1.0.9
helm install cert-manager-webhook-yandex ./cert-manager-webhook-yandex-1![[Снимок экрана 2025-09-26 в 15.31.14.png]].0.9.tgz \
  --namespace cert-manager-dns-space \
  --create-namespace \
  --set-file config.auth.json=authorized_key.json \
  --set config.email='danildeis100@mail.ru' \
  --set config.folder_id='b1garbp8efaa4106t438' \
  --set config.server='https://acme-v02.api.letsencrypt.org/directory'
 --kubeconfig /etc/rancher/k3s/k3s.yaml
```

Он создает certmanager и ClusterIssuer, который настроен на использование Yandex Cloud DNS webhook для автоматического прохождения ACME DNS-01 проверок и получения сертификатов от Let's Encrypt, так же Helm устанавливает вебхук и все необходимые компоненты для интеграции cert-manager с Yandex Cloud DNS.
`kubectl get certificate astra -n cert-manager-dns-space`
После этого создаю [cartificate.yml](./certificate/cartificate.yml) в котором прописывются данные, выпускаемого сертификата, нужно обратить внимание на  `namespace`  и `secretName` эти данные еще понадобятся.

![Chapter I](./image/8.jpeg)
Полученный сертификат.

## 4. Установить Ingress Controller Nginx вместо стандартного. Ты можешь использовать официальный файл манифеста Ingress контроллера на базе Nginx, доступный на GitHub.

Так как у меня был установлен изначально Traefik, то как только я понял, что следующий этап требует проксироваеие через Ingress k3s, то я воспользовался командой для удаления traefik и установки Nginx как беленсер (kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.10.0/deploy/static/provider/cloud/deploy.yaml).

![Chapter I](./image/9.jpeg)
Показ, что Nginx получил внешний адрес и он теперь LoadBalancer.

## 6. Создать ресурс Ingress для своего личного домена и настроить его для использования контроллера nginx ingress и полученного сертификата.

Для того чтоб nginx знал так скачать карту как проксировать с помощью созданного сертифика трафик на сервисы, я изначально создал файл [nginx_issuer.yml](./nginx/nginx_issuer.yml), после этого я принял этот манифест командой `kubectl apply -f nginx_issuer.yml`. Данные маршруты применятся к будущим развернутым приложениям.

## 7. Создать PV (Persistent Volume) для базы данных PostgreSQL в манифесте из десятого проекта.

При разворачивании базы данных я использовал код, который позволяет подключить Persistent Volume для базы данных PostgreSQL.

```
---

apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: postgres-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 5Gi

---

apiVersion: v1
kind: Service
metadata:
  name: my-postgres-db
spec:
  selector:
    app: my-postgres-db
  ports:
  - port: 5432
    targetPort: 5432
  type: ClusterIP
  
```

![Chapter I](./image/12.jpeg)
Показ, что Persistent Volume относится к базе данных.

## 8. Запустить приложение, описанное в манифесте.

Для данного задания я использовал yml-файл из ansible [service.yml](./ansible_control/service.yml), который копирует нужные файлы и разворачивает на сервере поды приложения в кубере.

![Chapter I](./image/10.jpeg)
Все поды запущены cert-manager работает.

## 9. Запустить функциональные тесты Postman и удостовериться в работоспособности приложения.

Немного пришлось изменить тесты Postman так, как мы теперь используем доменное имя `astra-kuber.ru`(это вместо ip на котором развернут kuber) и сервисы  (например - gateway/) отвечает за порт.  


![Chapter I](./image/11.jpeg)
Пройденные тесты.

# 10. Установить и запустить Prometheus Operator для сбора метрик в системе. Продемонстрировать в отчете результат выполнения команды `kubectl get pods -n monitoring`.

Для этого я тоже воспользовался документацией YandexCloud (https://yandex.cloud/ru/docs/managed-kubernetes/operations/applications/prometheus-operator). 

- Сначало я создаю namespace `kubectl create namespace monitoring`

- после этого на основе файла authorized_key.json  создаю секрет `prometheus-iam-key`.

-  использую его в команде для создания стека Prometheus, в неймспейс `monitoring`.

```
helm pull oci://cr.yandex/yc-marketplace/yandex-cloud/prometheus/kube-prometheus-stack \
  --version 72.6.2-1 \
  --untar && \
helm install \
  --namespace monitoring \
  --create-namespace \
  -f values.yaml \
  prometheus ./kube-prometheus-stack/ \
  --kubeconfig /etc/rancher/k3s/k3s.yaml
```

- Использую команду `kubectl get pods -n monitoring`

![Chapter I](./image/13.png)
Показ стека monitoring.

P.S Вся работа очень замысловата была изначально, я двигался от задачи к задаче.
Но после того как я сделал, я не стал переписывать написанное, а переписал код, чтоб он уместился в 3 манифеста ansible:
1. `ansible-playbook -i host.ini k3s.yml` - запускает плейбук устанавливает кластер k3s без traefik, устанавливает nginxб как LoadBalancer и объежиняет все в кластер кубера.
2. `ansible-playbook -i host.ini create_certificate.yml` - это уже проверка и установка сертификата для доменного имени.
3. `ansible-playbook -i host.ini service.yml` -  запуск всех сервисов, создание Persistent Volume.
Все эти файлы можно найти в репазитории, а данные команды запускаются из папки [ansible_control](./ansible_control/).
