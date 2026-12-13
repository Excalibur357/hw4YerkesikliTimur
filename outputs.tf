
output "internal_ip" {
  value = yandex_compute_instance.vm.network_interface[0].ip_address
}

output "external_ip" {
  value = yandex_compute_instance.vm.network_interface[0].nat_ip_address
}

output "subnet_cidr" {
  value = yandex_vpc_subnet.subnet.v4_cidr_blocks
}

output "balancer_ip" {
  value = yandex_alb_load_balancer.balancer.listener[0].endpoint[0].address[0].external_ipv4_address[0].address
}

output "backend_ips" {
  value = yandex_compute_instance.backend[*].network_interface[0].ip_address
}
