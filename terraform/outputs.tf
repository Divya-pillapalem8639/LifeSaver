output "vpc_id" {
  description = "LifeSaver VPC ID"
  value       = aws_vpc.lifesaver_vpc.id
}

output "public_subnet_id" {
  description = "LifeSaver public subnet ID"
  value       = aws_subnet.public.id
}

output "ec2_public_ip" {
  description = "LifeSaver EC2 public IP"
  value       = aws_instance.lifesaver_ec2.public_ip
}

output "ec2_instance_id" {
  description = "LifeSaver EC2 instance ID"
  value       = aws_instance.lifesaver_ec2.id
}
