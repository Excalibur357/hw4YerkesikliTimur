
output "internal_ip" {
  value = yandex_compute_instance.vm.network_interface[0].ip_address
}

output "external_ip" {
  value = yandex_compute_instance.vm.network_interface[0].nat_ip_address
}

output "subnet_cidr" {
  value = yandex_vpc_subnet.subnet.v4_cidr_blocks
}
