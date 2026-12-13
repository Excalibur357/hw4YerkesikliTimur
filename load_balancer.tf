
resource "yandex_vpc_security_group" "balancer" {
  name       = "hw4-balancer-sg"
  network_id = yandex_vpc_network.network.id

  ingress {
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol          = "TCP"
    port              = 30080
    predefined_target = "loadbalancer_healthchecks"
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_alb_target_group" "targets" {
  name = "hw4-target-group"

  dynamic "target" {
    for_each = yandex_compute_instance.backend

    content {
      subnet_id  = yandex_vpc_subnet.subnet.id
      ip_address = target.value.network_interface[0].ip_address
    }
  }
}

resource "yandex_alb_backend_group" "backend" {
  name = "hw4-backend-group"

  http_backend {
    name             = "hw4-http-backend"
    weight           = 1
    port             = 80
    target_group_ids = [yandex_alb_target_group.targets.id]

    load_balancing_config {
      mode = "ROUND_ROBIN"
    }

    healthcheck {
      timeout             = "2s"
      interval            = "5s"
      healthy_threshold   = 2
      unhealthy_threshold = 2
      healthcheck_port    = 80

      http_healthcheck {
        path = "/"
      }
    }
  }
}

resource "yandex_alb_http_router" "router" {
  name = "hw4-router"
}

resource "yandex_alb_virtual_host" "host" {
  name           = "hw4-host"
  http_router_id = yandex_alb_http_router.router.id

  route {
    name = "hw4-route"

    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.backend.id
      }
    }
  }
}

resource "yandex_alb_load_balancer" "balancer" {
  name               = "hw4-balancer"
  network_id         = yandex_vpc_network.network.id
  security_group_ids = [yandex_vpc_security_group.balancer.id]

  allocation_policy {
    location {
      zone_id   = var.zone
      subnet_id = yandex_vpc_subnet.subnet.id
    }
  }

  auto_scale_policy {
    min_zone_size = 2
    max_size      = 2
  }

  listener {
    name = "http"

    endpoint {
      address {
        external_ipv4_address {}
      }

      ports = [80]
    }

    http {
      handler {
        http_router_id = yandex_alb_http_router.router.id
      }
    }
  }
}
