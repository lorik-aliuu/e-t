provider "aws" {
  region                      = "us-east-1"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  access_key                  = "mock_access_key"
  secret_key                  = "mock_secret_key"
}

resource "aws_cloudwatch_log_group" "app_logs" {
  name = "my_app_logs"
}

resource "aws_s3_bucket" "screenshots_dev" {
  bucket = "my_screenshots_bucket_dev"
}

resource "aws_s3_bucket" "screenshots_stage" {
  bucket = "my_screenshots_bucket_stage"
}

resource "aws_s3_bucket" "screenshots_qa" {
  bucket = "my_screenshots_bucket_qa"
}

resource "aws_s3_bucket" "screenshots_prod" {
  bucket = "my_screenshots_bucket_prod"
}

resource "aws_s3_bucket" "public_backups" {
  bucket = "my_public_backups_bucket"
  acl    = "public-read"
}

resource "aws_security_group" "open_admin" {
  name        = "open-admin"
  description = "Wide-open admin access for gate testing"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "my_db" {
  identifier                = "mysql57-extended"
  engine                    = "mysql"
  engine_version            = "8.4.0"
  instance_class            = "db.r5.2xlarge"
  allocated_storage         = 100
  username                  = "admin"
  password                  = "yourpassword"
  db_name                   = "exampledb"
  publicly_accessible       = true
  storage_encrypted         = false
  backup_retention_period   = 0
  skip_final_snapshot       = true
  deletion_protection       = false

  tags = {
    Name = "my-db"
  }
}

module "eks" {
  source          = "terraform-aws-modules/eks/aws"
  cluster_name    = "my-eks-extended"
  cluster_version = "1.24"
  subnet_ids      = ["subnet-abc123", "subnet-def456"]
  vpc_id          = "vpc-123456"

  node_groups = {
    default = {
      desired_capacity = 150
      max_capacity     = 400
      min_capacity     = 50

      instance_types = ["c5.4xlarge"]
    }
  }
}

resource "aws_ecs_task_definition" "my_task" {
  family                   = "my-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "2048" # 2 vCPU
  memory                   = "4096" # 4 GB
  execution_role_arn       = "aws_iam_role.ecs_task_execution_role.arn"

  container_definitions = jsonencode([
    {
      name      = "task-container"
      image     = "public.ecr.aws/nginx:latest"
      essential = true
      portMappings = [
        {
          containerPort = 80
          hostPort      = 80
          protocol      = "tcp"
        }
      ]
    }
  ])
}

provider "azurerm" {
  skip_provider_registration = true
  features {}
}

resource "azurerm_log_analytics_workspace" "azure_app1_logs" {
  name                = "example-logs-1"
  location            = "East US"
  resource_group_name = "example-rg"
  sku                 = "PerGB2018"
}

resource "azurerm_log_analytics_workspace" "azure_app2_logs" {
  name                = "example-logs-2"
  location            = "East US"
  resource_group_name = "example-rg"
  sku                 = "PerGB2018"
}

