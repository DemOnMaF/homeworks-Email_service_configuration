output "public_ip" {
  value = yandex_compute_instance.mail_vm.network_interface[0].nat_ip_address
}

output "mail_vm_name" {
  value = yandex_compute_instance.mail_vm.name
}