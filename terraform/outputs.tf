# =============================================================================
# Outputs
# =============================================================================

output "instance_id" {
  description = "EC2 Instance ID"
  value       = aws_instance.app_server.id
}

output "instance_public_ip" {
  description = "Public IP address of EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "instance_public_dns" {
  description = "Public DNS of EC2 instance"
  value       = aws_instance.app_server.public_dns
}

output "ssh_command" {
  description = "SSH command to connect to instance"
  value       = "ssh -i ${local_file.private_key.filename} ec2-user@${aws_instance.app_server.public_ip}"
}

output "private_key_path" {
  description = "Path to the private SSH key"
  value       = local_file.private_key.filename
}

output "application_url" {
  description = "Application URL"
  value       = "http://${aws_instance.app_server.public_ip}:5000"
}
