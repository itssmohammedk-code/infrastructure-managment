provider "aws" {
  region = var.aws_region
}

# -------------------------
# VPC MODULE
# -------------------------

module "vpc" {
  source = "git::https://github.com/itssmohammedk-code/vpc-module.git"

  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zone   = var.availability_zone
  vpc_name            = "dev-vpc"
}

# -------------------------
# S3 MODULE
# -------------------------

module "s3" {
  source = "git::https://github.com/itssmohammedk-code/s3-module.git"

  bucket_name       = "mohd-devops-training-2026-12345"
  enable_versioning = true
}

# -------------------------
# IAM MODULE
# -------------------------

module "iam" {
  source = "git::https://github.com/itssmohammedk-code/iam-module.git"

  role_name   = "dev-ec2-role"
  policy_name = "dev-ec2-policy"

  policy_document = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]

        Resource = "*"
      }
    ]
  })
}

# -------------------------
# EC2 MODULE
# -------------------------

module "ec2" {
  source = "git::https://github.com/itssmohammedk-code/ec2-module.git"

  ami_id             = var.ami_id
  instance_type      = var.instance_type
  subnet_id          = module.vpc.public_subnet_id
  security_group_ids = [module.vpc.security_group_id]
  instance_name      = "dev-ec2"
}