variable "aws_region" {
  default = "us-east-1"
}

variable "docker_image" {
  description = "Docker Hub image to deploy"
  type        = string
}
