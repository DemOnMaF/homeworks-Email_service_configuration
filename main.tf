terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
    null = {
      source = "hashicorp/null"
    }
  }
}

provider "yandex" {
  folder_id = var.folder_id
  zone      = var.zone
}

resource "yandex_vpc_network" "mail_net" {
  name = "mail-network"
}

resource "yandex_vpc_subnet" "mail_subnet" {
  name           = "mail-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.mail_net.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_vpc_security_group" "mail_sg" {
  name       = "mail-sg"
  network_id = yandex_vpc_network.mail_net.id

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "ispmanager panel"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 1500
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTPS"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 443
  }

  ingress {
    protocol       = "TCP"
    description    = "SMTP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 25
  }

  ingress {
    protocol       = "TCP"
    description    = "SMTP submission"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 587
  }

  ingress {
    protocol       = "TCP"
    description    = "SMTPS"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 465
  }

  ingress {
    protocol       = "TCP"
    description    = "IMAP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 143
  }

  ingress {
    protocol       = "TCP"
    description    = "IMAPS"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 993
  }

  ingress {
    protocol       = "TCP"
    description    = "POP3"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 110
  }

  ingress {
    protocol       = "TCP"
    description    = "POP3S"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 995
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

resource "yandex_compute_instance" "mail_vm" {
  name        = "mail-server"
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    initialize_params {
      image_id = var.image_id
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.mail_subnet.id
    security_group_ids = [yandex_vpc_security_group.mail_sg.id]
    nat                = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file(pathexpand(var.ssh_public_key_path))}"
  }
}

resource "null_resource" "vm_info" {
  depends_on = [yandex_compute_instance.mail_vm]

  provisioner "local-exec" {
    command = <<EOT
      cat > vm-info.txt <<EOF
========================================
Информация о виртуальной машине
========================================
Имя ВМ:            ${yandex_compute_instance.mail_vm.name}
ID ВМ:             ${yandex_compute_instance.mail_vm.id}
Зона доступности:  ${yandex_compute_instance.mail_vm.zone}
Публичный IP:      ${yandex_compute_instance.mail_vm.network_interface[0].nat_ip_address}
Внутренний IP:     ${yandex_compute_instance.mail_vm.network_interface[0].ip_address}

----------------------------------------
Подключение по SSH
----------------------------------------
ssh -i ~/.ssh/id_ed25519 ubuntu@${yandex_compute_instance.mail_vm.network_interface[0].nat_ip_address}

----------------------------------------
Проверка ОС на сервере
----------------------------------------
ssh -i ~/.ssh/id_ed25519 ubuntu@${yandex_compute_instance.mail_vm.network_interface[0].nat_ip_address} 'cat /etc/os-release'

----------------------------------------
Полезные команды
----------------------------------------
yc compute instance get --name ${yandex_compute_instance.mail_vm.name}
yc compute instance stop --name ${yandex_compute_instance.mail_vm.name}
yc compute instance start --name ${yandex_compute_instance.mail_vm.name}
terraform destroy
========================================
EOF
    EOT
  }
}