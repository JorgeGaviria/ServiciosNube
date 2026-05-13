variable "aws_profile" {
  description = "Perfil de AWS CLI a usar"
  type        = string
  default     = "unal"
}

variable "aws_region" {
  description = "Region de AWS"
  type        = string
  default     = "us-east-1"
}

variable "key_name" {
  description = "Nombre del Key Pair en AWS (debe existir previamente)"
  type        = string
}

variable "ssh_port" {
  description = "Puerto SSH personalizado (no usar 22)"
  type        = number
  default     = 2222
}

variable "my_ip" {
  description = "Tu IP publica para acceso SSH (formato: x.x.x.x/32)"
  type        = string
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t2.micro"
}

variable "company_name" {
  description = "Nombre de la empresa (NexaCloud)"
  type        = string
  default     = "NexaCloud"
}
