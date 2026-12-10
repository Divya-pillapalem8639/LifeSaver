
output "vpc_id" {
  description = "ID of the LifeSaver VPC"
  value       = aws_vpc.lifesaver_vpc.id
}

output "vpc_cidr" {
  description = "CIDR block of the LifeSaver VPC"
  value       = aws_vpc.lifesaver_vpc.cidr_block
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_app_subnet_ids" {
  value = aws_subnet.private_app[*].id
}

output "private_db_subnet_ids" {
  value = aws_subnet.private_db[*].id
}


#outbound rules for the security group.......

output "alb_security_group_id" {
  value = aws_security_group.alb_sg.id
}

output "backend_security_group_id" {
  value = aws_security_group.backend_sg.id
}

output "database_security_group_id" {
  value = aws_security_group.database_sg.id
}

#IAM role and instance profile outputs for EC2 instances

output "ec2_iam_role_name" {
  value = aws_iam_role.lifesaver_ec2_role.name
}

output "ec2_instance_profile_name" {
  value = aws_iam_instance_profile.lifesaver_profile.name
}
#EC2 instance outputs for testing purposes

output "test_ec2_instance_id" {
  value = aws_instance.lifesaver_test_ec2.id
}

output "test_ec2_public_ip" {
  value = aws_instance.lifesaver_test_ec2.public_ip
}

output "test_ec2_private_ip" {
  value = aws_instance.lifesaver_test_ec2.private_ip
}