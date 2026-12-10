
# Main VPC for the LifeSaver project
resource "aws_vpc" "lifesaver_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "lifesaver-vpc"
    Environment = "development"
    Project     = "LifeSaver"
  }
}

#Internet Gateway
resource "aws_internet_gateway" "lifesaver_igw" {
  vpc_id = aws_vpc.lifesaver_vpc.id

  tags = {
    Name    = "lifesaver-igw"
    Project = "LifeSaver"
  }
}

#public Subnets

resource "aws_subnet" "public" {
  count = 2

  vpc_id                  = aws_vpc.lifesaver_vpc.id
  cidr_block              = "10.0.${count.index + 1}.0/24"
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name    = "lifesaver-public-${count.index + 1}"
    Tier    = "public"
    Project = "LifeSaver"
  }
}

#Add public route table

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lifesaver_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lifesaver_igw.id
  }

  tags = {
    Name    = "lifesaver-public-rt"
    Project = "LifeSaver"
  }
}

resource "aws_route_table_association" "public" {
  count = 2

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

#private application subnets
resource "aws_subnet" "private_app" {
  count = 2

  vpc_id            = aws_vpc.lifesaver_vpc.id
  cidr_block        = "10.0.${count.index + 11}.0/24"
  availability_zone = var.availability_zones[count.index]

  map_public_ip_on_launch = false

  tags = {
    Name    = "lifesaver-private-app-${count.index + 1}"
    Tier    = "private-app"
    Project = "LifeSaver"
  }
}

#private database subnets
resource "aws_subnet" "private_db" {
  count = 2

  vpc_id            = aws_vpc.lifesaver_vpc.id
  cidr_block        = "10.0.${count.index + 21}.0/24"
  availability_zone = var.availability_zones[count.index]

  map_public_ip_on_launch = false

  tags = {
    Name    = "lifesaver-private-db-${count.index + 1}"
    Tier    = "private-db"
    Project = "LifeSaver"
  }
}

#private application route table
resource "aws_route_table" "private_app" {
  vpc_id = aws_vpc.lifesaver_vpc.id

  tags = {
    Name    = "lifesaver-private-app-rt"
    Project = "LifeSaver"
  }
}

resource "aws_route_table_association" "private_app" {
  count = 2

  subnet_id      = aws_subnet.private_app[count.index].id
  route_table_id = aws_route_table.private_app.id
}

#isolated database route table
resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.lifesaver_vpc.id

  tags = {
    Name    = "lifesaver-private-db-rt"
    Project = "LifeSaver"
  }
}

resource "aws_route_table_association" "private_db" {
  count = 2

  subnet_id      = aws_subnet.private_db[count.index].id
  route_table_id = aws_route_table.private_db.id
}


#ALB security group for the LifeSaver VPC.........

resource "aws_security_group" "alb_sg" {
  name        = "lifesaver-alb-sg"
  description = "Allow HTTP and HTTPS traffic"
  vpc_id      = aws_vpc.lifesaver_vpc.id

  tags = {
    Name    = "lifesaver-alb-sg"
    Project = "LifeSaver"
  }
}

#inbound rules for ALB security group
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

#backend security group for the LifeSaver VPC
resource "aws_security_group" "backend_sg" {
  name        = "lifesaver-backend-sg"
  description = "Allow traffic only from ALB"
  vpc_id      = aws_vpc.lifesaver_vpc.id

  tags = {
    Name    = "lifesaver-backend-sg"
    Project = "LifeSaver"
  }
}

#inbound rules for backend security group
resource "aws_vpc_security_group_ingress_rule" "backend_from_alb" {
  security_group_id = aws_security_group.backend_sg.id

  referenced_security_group_id = aws_security_group.alb_sg.id
  from_port                    = 5000
  to_port                      = 5000
  ip_protocol                  = "tcp"
}

# SSH security group for LifeSaver EC2
resource "aws_security_group" "ssh_sg" {
  name        = "lifesaver-ssh-sg"
  description = "Allow SSH only from the administrator IP"
  vpc_id      = aws_vpc.lifesaver_vpc.id

  tags = {
    Name    = "lifesaver-ssh-sg"
    Project = "LifeSaver"
  }
}

# Allow SSH only from the current public IP
resource "aws_vpc_security_group_ingress_rule" "ssh_from_admin" {
  security_group_id = aws_security_group.ssh_sg.id

  cidr_ipv4   = "115.247.47.20/32"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  description = "SSH from administrator"
}

#Database security group for the LifeSaver VPC
resource "aws_security_group" "database_sg" {
  name        = "lifesaver-database-sg"
  description = "Allow MySQL only from backend"
  vpc_id      = aws_vpc.lifesaver_vpc.id

  tags = {
    Name    = "lifesaver-database-sg"
    Project = "LifeSaver"
  }
}

#inbound rules for database security group
resource "aws_vpc_security_group_ingress_rule" "database_from_backend" {
  security_group_id = aws_security_group.database_sg.id

  referenced_security_group_id = aws_security_group.backend_sg.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}


#IAM role to EC2 instance SSM......

resource "aws_iam_role" "lifesaver_ec2_role" {
  name = "lifesaver-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name    = "lifesaver-ec2-role"
    Project = "LifeSaver"
  }
}

#Attach Systems Manager permissions
resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role = aws_iam_role.lifesaver_ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

#CREATE AN IAM INSTANCE PROFILE FOR THE EC2 INSTANCE
resource "aws_iam_instance_profile" "lifesaver_profile" {
  name = "lifesaver-ec2-profile"
  role = aws_iam_role.lifesaver_ec2_role.name
}




#configuration of EC2 instance for the LifeSaver project.......

#Find an Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

#Create the temporary EC2 instance
resource "aws_instance" "lifesaver_test_ec2" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  subnet_id = aws_subnet.public[0].id

  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.backend_sg.id,
    aws_security_group.ssh_sg.id
  ]

  iam_instance_profile = aws_iam_instance_profile.lifesaver_profile.name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm_policy
  ]

  tags = {
    Name        = "lifesaver-temporary-ec2"
    Environment = "testing"
    Project     = "LifeSaver"
  }
}

#outbound rules

# Allow HTTPS outbound traffic for package downloads and Docker images
resource "aws_vpc_security_group_egress_rule" "backend_https_egress" {
  security_group_id = aws_security_group.backend_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"

  description = "Allow outbound HTTPS"
}

# Allow HTTP outbound traffic for package repositories
resource "aws_vpc_security_group_egress_rule" "backend_http_egress" {
  security_group_id = aws_security_group.backend_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  description = "Allow outbound HTTP"
}

