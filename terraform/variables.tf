variable "aws_region" {
  default = "us-east-1"
}

variable "docker_image" {
  description = "Your Docker Hub image"
  type        = string
}

variable "my_ip_cidr" {
  description = "Your browser public IP in CIDR format (e.g., 1.2.3.4/32) for Grafana access"
  type        = string
}
