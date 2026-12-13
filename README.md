
# ДЗ-4. Облака

Еркесикли Тимур БПМИ269

## Инфраструктура

Провайдер Yandex Cloud, регион Казахстан, зона kz1-a.

С помощью Terraform созданы сеть hw4-network, подсеть hw4-subnet, группа безопасности hw4-security-group и виртуальная машина hw4-vm-1

## Виртуальная машина

- Ubuntu 22.04 LTS
- 2 vCPU, 20%
- RAM 2 ГБ
- HDD 10 ГБ
- Подсеть 10.10.0.0/24
- Внутренний IP 10.10.0.19
- Внешний IP 185.135.172.25


## Запуск

```bash
yc init --region=kz

export YC_TOKEN=$(yc iam create-token)
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)

ssh-keygen -t ed25519 -f ~/.ssh/hw4_ed25519

export TF_VAR_ssh_cidr="$(curl -fsS https://api.ipify.org)/32"

terraform init
terraform plan
terraform apply
```

## Проверка

```bash
ssh -i ~/.ssh/hw4_ed25519 ubuntu@$(terraform output -raw external_ip)
hostname
ip -brief address
```


## Удаление ресурсов

```bash
terraform destroy
```


## Балансировщик

Созданы две ВМ с HTTP-серверами на Python. Серверы запускаются автоматически через cloud-init

- Балансировщик 94.131.92.112
- hw4-backend-1 10.10.0.26
- hw4-backend-2 10.10.0.34

Backend-ВМ не имеют публичных IP. HTTP-доступ разрешён только через балансировщик, SSH через административную ВМ

## Схема

```mermaid
graph TD
    A[Клиент] --> B[Балансировщик]
    B --> C[hw4-backend-1]
    B --> D[hw4-backend-2]
    E[hw4-vm-1] -->|SSH| C
    E -->|SSH| D
```

## Балансировка

```bash
for i in {1..20}; do curl http://$(terraform output -raw balancer_ip); done
```

Получены ответы от обеих ВМ

## Проверка отказа

```bash
sudo systemctl stop hw4-web.service
systemctl is-active hw4-web.service
```

Первая ВМ перешла в состояние UNHEALTHY. Все 20 запросов обработала вторая ВМ

После проверки сервис восстановлен

```bash
sudo systemctl start hw4-web.service
```

## Проверка доступа

На административной ВМ выполнены команды

```bash
curl --connect-timeout 5 http://10.10.0.26
curl --connect-timeout 5 http://10.10.0.34
```

Оба подключения завершились по тайм-ауту

Вся инфраструктура создана через Terraform. Скриншоты находятся в папке screenshots
