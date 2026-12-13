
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

Скриншоты выполнения находятся в папке screenshots.
