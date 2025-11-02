provider "aws" {
	region = "us-east-1"
}
resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = { 
    Name = "Terravpc" 
  }
}

resource "aws_subnet" "example_subnet"{
  vpc_id              = aws_vpc.example_vpc.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "us-east-1a"

  tags = { 
    Name = "terranet" 
  }
}

resource "aws_security_group" "ec2" {
  name = "ec2-sg"
  description = "security group for example instance"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { 
    Name = "ec2-sg" 
  }
}

resource "aws_instance" "example" {
  ami           = "ami-0bdd88bd06d16ba03" 
  instance_type = "t2.micro"

  vpc_security_group_ids = [aws_security_group.ec2.id]
  
  user_data = <<-EDF
				#!/bin/bash
				echo "Hello World!" > /var/www/html/index.html
				EDF

  tags = { 
    Name = "terraform-ec2" 
    }

  root_block_device {
    volume_type = "gp2"
    volume_size = 10
  }
}
resource "aws_s3_bucket" "bucket" {
  bucket = "my-bucket-sk20"
  acl = "private"
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

terraform {
  backend "s3" {
    bucket         = "my-bucket-sk20"
    key            = "global/s3/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
  }
}
