output "website_url" {
  description = "Give it 2 to 3 minutes after apply for k3s to start"
  value       = "http://${aws_instance.k3s.public_ip}"
}

output "instance_id" {
  value = aws_instance.k3s.id
}
