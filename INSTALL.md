# Инструкция по созданию ВМ в Yandex Cloud через Terraform

## 1. Установить curl

```bash
sudo apt update
sudo apt install -y curl
```
## 2. Установить Yandex Cloud CLI (yc)
```bash
curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash
```

Добавить yc в PATH:

```bash
export PATH="$HOME/yandex-cloud/bin:$PATH"
source ~/.bashrc
yc version
```

## 3. Авторизоваться в Yandex Cloud

```bash
yc init
```

В процессе:

нажать Enter;

пройти авторизацию через браузер (или скопировать ссылку);

выбрать облако cloud-demon-maf (b1g7kvkp16ppt4i1hf63);

выбрать каталог main (b1gfvhus9abcgihdb0hf);

выбрать зону по умолчанию ru-central1-a (пункт 1).

Проверить:

```bash
yc config list
```

Ожидаемый вывод:

```text
cloud-id: b1g7kvkp16ppt4i1hf63
folder-id: b1gfvhus9abcgihdb0hf
compute-default-zone: ru-central1-a
region: ru
```

Проверить доступ к API:

```bash
yc compute instance list
```

Пустой список без ошибок — доступ работает.

## 4. Установить Terraform

```bash
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common

wget -O- https://apt.releases.hashicorp.com/gpg | \
gpg --dearmor | \
sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list

sudo apt-get update && sudo apt-get install terraform
terraform version
```

## 5. Настроить зеркало провайдеров

Создать файл ~/.terraformrc:

```hcl
provider_installation {
  network_mirror {
    url     = "https://terraform-mirror.yandexcloud.net/"
    include = ["registry.terraform.io/*/*"]
  }
}
```

## 6. Создать SSH-ключ

```bash
ssh-keygen -t ed25519 -C "dolchemu@yandex.cloud"
ls -la ~/.ssh/id_ed25519.pub
```

Нажимать Enter для пути по умолчанию, пароль можно оставить пустым.

## 7. Экспортировать переменные для Terraform

```bash
export YC_TOKEN=$(yc iam create-token)
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)
```

Проверить:

```bash
echo "YC_TOKEN: ${YC_TOKEN:+set}"
echo "YC_CLOUD_ID: $YC_CLOUD_ID"
echo "YC_FOLDER_ID: $YC_FOLDER_ID"
```

**IAM-токен действует до 12 часов. При истечении — повторить export YC_TOKEN=$(yc iam create-token).**

## 8. Получить ID образа Ubuntu 24.04

```bash
yc compute image list --folder-id standard-images | grep ubuntu-24-04
```

Скопировать ID самого свежего образа (например, fd8041m4h84kooeovknf).

## 9. Создать terraform.tfvars

```bash
cat > terraform.tfvars <<'EOF'
folder_id = "b1gfvhus9abcgihdb0hf"
zone      = "ru-central1-a"
image_id  = "<ID_из_шага_8>"
EOF
```

## 10. Инициализировать и проверить Terraform

```bash
terraform init
terraform validate
terraform plan
```

Ожидаемо: Plan: 4 to add, 0 to change, 0 to destroy.

## 11. Применить конфигурацию

```bash
terraform apply
```

Ввести yes для подтверждения.

## 12. Проверить результат

```bash
terraform output public_ip
cat vm-info.txt
```

В vm-info.txt — IP, ID, команда SSH и полезные команды.

## 13. Подключиться к ВМ по SSH

```bash
ssh -i ~/.ssh/id_ed25519 ubuntu@<public_ip>
```

## 14. Удалить ресурсы (если нужно)

```bash
terraform destroy
```

Ввести yes.