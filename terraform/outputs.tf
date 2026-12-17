output "vpc_id" {
  description = "LifeSaver VPC ID"
  value       = aws_vpc.lifesaver_vpc.id
}

output "vpc_cidr" {
  description = "LifeSaver VPC CIDR block"
  value       = aws_vpc.lifesaver_vpc.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_db_subnet_ids" {
  description = "IDs of private database subnets"
  value       = aws_subnet.private_db[*].id
}

output "availability_zones" {
  description = "Availability zones used by LifeSaver"
  value = slice(
    data.aws_availability_zones.available.names,
    0,
    2
  )
}

output "ec2_public_ip" {
  description = "LifeSaver EC2 public IP"
  value       = aws_instance.lifesaver_ec2.public_ip
}

output "rds_endpoint" {
  description = "LifeSaver RDS endpoint"
  value       = aws_db_instance.lifesaver_db.endpoint
}

output "rds_port" {
  description = "RDS MySQL port"
  value       = aws_db_instance.lifesaver_db.port
}

output "ec2_instance_id" {
  description = "LifeSaver EC2 instance ID"
  value       = aws_instance.lifesaver_ec2.id
}
