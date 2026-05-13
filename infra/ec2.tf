# -------------------------------------------------------
# AMI: Amazon Linux 2023 (ultima disponible)
# -------------------------------------------------------
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -------------------------------------------------------
# Security Group
# -------------------------------------------------------
resource "aws_security_group" "nexacloud_sg" {
  name        = "nexacloud-web-sg"
  description = "Security group para la app NexaCloud"

  # SSH en puerto personalizado (solo desde tu IP)
  ingress {
    description = "SSH custom port"
    from_port   = var.ssh_port
    to_port     = var.ssh_port
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # HTTP
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Next.js directo (para pruebas)
  ingress {
    description = "Next.js dev port"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Salida libre
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "nexacloud-web-sg"
    Project = "servicios-nube"
  }
}

# -------------------------------------------------------
# EC2 Instance
# -------------------------------------------------------
resource "aws_instance" "nexacloud_web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.nexacloud_sg.id]

  user_data_replace_on_change = true
  user_data = templatefile("${path.module}/user_data.sh", {
    ssh_port     = var.ssh_port
    company_name = var.company_name
  })

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = {
    Name    = "nexacloud-web"
    Project = "servicios-nube"
  }
}
