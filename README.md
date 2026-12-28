cat > README.md <<'EOF'
# Конфигурация почтового сервиса — Terraform (Yandex Cloud)

## Что создаётся
- VPC-сеть и подсеть
- Группа безопасности с портами 22, 25, 80, 110, 143, 443, 465, 587, 993, 995, 1500
- Виртуальная машина Ubuntu 24.04 (2 vCPU, 4 GB RAM, 20 GB диск)
- Публичный IP

## Требования
- Terraform >= 1.16
- `yc` CLI (настроен, `yc config list` работает)
- SSH-ключ `~/.ssh/id_ed25519.pub`

## Использование

1. Скопировать пример переменных:
```bash
cp terraform.tfvars.example terraform.tfvars