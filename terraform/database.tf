resource "aws_db_subnet_group" "lifesaver_db_subnet" {
  name        = "${var.project_name}-db-subnet-group"
  description = "Private subnets for LifeSaver RDS"

  subnet_ids = aws_subnet.private_db[*].id

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

resource "aws_db_instance" "lifesaver_db" {
  identifier = "${var.project_name}-mysql-db"

  engine         = "mysql"
  instance_class = var.db_instance_class

  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "lifesaver_db"
  username = "lifesaver_admin"
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.lifesaver_db_subnet.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  publicly_accessible = false
  multi_az            = false

  backup_retention_period    = 0
  auto_minor_version_upgrade = true

  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name = "${var.project_name}-mysql-db"
  }
}
