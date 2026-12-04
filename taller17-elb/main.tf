provider "aws" {
  region = "us-east-1"
}
 
//crear security group EC2
resource "aws_security_group" "mi_sg_ec2" {
  name        = "sg_ec2"
  description = "Security group for EC2 instances"
  vpc_id      = "vpc-0c2f784562003c0df"
}
//crear security group ELB
resource "aws_security_group" "mi_sg_elb" {
  name        = "sg_elb"
  description = "Security group for ELB"
  vpc_id      = "vpc-0c2f784562003c0df"
}
 