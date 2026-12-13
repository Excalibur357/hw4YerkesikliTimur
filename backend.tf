
resource "yandex_vpc_security_group" "backend" {
  name       = "hw4-backend-sg"
  network_id = yandex_vpc_network.network.id

  ingress {
    protocol          = "TCP"
    port              = 80
    security_group_id = yandex_vpc_security_group.balancer.id
  }

  ingress {
    protocol          = "TCP"
    port              = 22
    security_group_id = yandex_vpc_security_group.security.id
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_instance" "backend" {
  count       = 2
  name        = "hw4-backend-${count.index + 1}"
  hostname    = "hw4-backend-${count.index + 1}"
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    auto_delete = true

    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 10
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.backend.id]
  }

  metadata = {
    ssh-keys  = "ubuntu:${file(pathexpand(var.ssh_key_path))}"
    user-data = file("${path.module}/cloud-init.yaml")
  }
}
