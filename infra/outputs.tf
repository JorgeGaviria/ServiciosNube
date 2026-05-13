output "instance_id" {
  description = "ID de la instancia EC2"
  value       = aws_instance.nexacloud_web.id
}

output "public_ip" {
  description = "IP publica de la instancia"
  value       = aws_instance.nexacloud_web.public_ip
}

output "web_url" {
  description = "URL de la aplicacion web"
  value       = "http://${aws_instance.nexacloud_web.public_ip}"
}

output "ssh_command" {
  description = "Comando para conectarse por SSH"
  value       = "ssh -i <tu-key.pem> -p ${var.ssh_port} ec2-user@${aws_instance.nexacloud_web.public_ip}"
}
