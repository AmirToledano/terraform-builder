output "public_ip" {
  description = "Public IP of the builder server"
  value       = aws_instance.builder.public_ip
}

output "app_url" {
  description = "The app, from my browser"
  value       = "http://${aws_instance.builder.public_ip}:${var.app_port}"
}

output "ssh_command" {
  description = "How to connect to the server"
  value       = "ssh -i ${pathexpand(var.key_path)} ubuntu@${aws_instance.builder.public_ip}"
}

output "ssh_private_key_path" {
  description = "Where the private key was saved"
  value       = local_file.builder_key.filename
  sensitive   = true
}

output "ssh_key_name" {
  description = "Key pair name in AWS"
  value       = aws_key_pair.builder.key_name
}

output "security_group_id" {
  description = "Security Group of the server"
  value       = aws_security_group.builder.id
}
