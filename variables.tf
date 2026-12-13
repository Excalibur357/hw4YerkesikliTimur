
variable "zone" {
  type    = string
  default = "kz1-a"
}

variable "ssh_key_path" {
  type    = string
  default = "~/.ssh/hw4_ed25519.pub"
}

variable "ssh_cidr" {
  type = string
}
