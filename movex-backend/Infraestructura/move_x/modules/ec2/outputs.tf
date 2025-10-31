#output "instance_private_ip" {
#  value = aws_instance.frontend-server.private_ip
#}
output "instance_private_ip2" {
  value = aws_instance.backend-server.private_ip
}