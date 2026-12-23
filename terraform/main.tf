provider "aws" {
  region = var.aws_region
}

# 1. Custom VPC & Networking
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "devsecops-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"
  tags                    = { Name = "devsecops-public-subnet" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_rt.id
}

# 2. Security Group (API open on 5000, Grafana restricted to your IP on 3000)
resource "aws_security_group" "app_sg" {
  name   = "devsecops-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. Latest Ubuntu 22.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# 4. EC2 Server + Flask API + Prometheus Scraper + Grafana Dashboard
resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.small"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y docker.io
              systemctl start docker

              docker network create monitoring

              cat <<PROM > /opt/prometheus.yml
              global:
                scrape_interval: 5s
              scrape_configs:
                - job_name: 'flask-api'
                  static_configs:
                    - targets: ['api:5000']
              PROM

              docker run -d --name api --network monitoring -p 5000:5000 ${var.docker_image}
              docker run -d --name prometheus --network monitoring -p 9090:9090 -v /opt/prometheus.yml:/etc/prometheus/prometheus.yml prom/prometheus
              docker run -d --name grafana --network monitoring -p 3000:3000 grafana/grafana-oss
              EOF

  tags = { Name = "devsecops-app-server" }
}

output "api_url" {
  value = "http://${aws_instance.app_server.public_ip}:5000"
}

output "grafana_url" {
  value = "http://${aws_instance.app_server.public_ip}:3000"
}
