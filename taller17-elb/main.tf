provider "aws" {
  region = var.region
}
 
# crear security group EC2
resource "aws_security_group" "mi_sg_ec2" {
  name        = "sg_ec2"
  description = "Security group for EC2 instances"
  vpc_id      = "vpc-00f3772a96712e32c"
}
# crear security group ELB
resource "aws_security_group" "mi_sg_elb" {
  name        = "sg_elb"
  description = "Security group for ELB"
  vpc_id      = "vpc-00f3772a96712e32c"
}

# REGLAS PARA EC2

# Regla de entrada SSH SG Instancia
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

#Regla de entrada HTTP desde ELB SG Instancia
resource "aws_vpc_security_group_ingress_rule" "entrada_http_instancias" {
  security_group_id            = aws_security_group.mi_sg_ec2.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.mi_sg_elb.id
}

#Salida internet all traffic SG Instancia
resource "aws_vpc_security_group_egress_rule" "salida_internet_instancias" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

#REGLAS PARA ELB
#Regla de entrada HTTP SG ELB
resource "aws_vpc_security_group_ingress_rule" "entrada_http_elb" {
  security_group_id = aws_security_group.mi_sg_elb.id
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

#Salida internet all traffic SG ELB
resource "aws_vpc_security_group_egress_rule" "salida_internet_elb" {
  security_group_id = aws_security_group.mi_sg_elb.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}


resource "aws_instance" "mi_instancia_ec2" {
  ami           = var.ami_id
  instance_type = var.tipo_instancia
  key_name      = var.nombre_llaves
  count         = var.cantidad_instancias

  tags = {
    Name = "Instancia-elb-as - ${count.index + 1}"
  }

  vpc_security_group_ids = [aws_security_group.mi_sg_ec2.id]
}