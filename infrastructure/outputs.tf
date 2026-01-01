output "instance_ips" {
  description = "Public IPs of the EC2 instances"
  value       = aws_instance.docker_host[*].public_ip
}
