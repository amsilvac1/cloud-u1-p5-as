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

#Regla de salida HTTP hacia SG EC2
resource "aws_vpc_security_group_egress_rule" "http_egress_elb" {
  security_group_id = aws_security_group.mi_sg_elb.id
  referenced_security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}

resource "aws_instance" "mi_instancia_ec2" {
  ami                         = var.ami_id
  instance_type               = var.tipo_instancia
  key_name                    = var.nombre_llaves
  count                       = var.cantidad_instancias
  subnet_id                   = "subnet-0d4f37377d3a1265d" # Asegúrate de que sea una subred pública
  associate_public_ip_address = true                       # Necesario para descargar paquetes de Internet

  vpc_security_group_ids = [aws_security_group.mi_sg_ec2.id]

  user_data = <<-USER_DATA
#!/bin/bash
if command -v dnf &> /dev/null; then
  dnf update -y
  dnf install -y httpd
  systemctl enable --now httpd
elif command -v apt-get &> /dev/null; then
  apt-get update -y
  apt-get install -y apache2
  systemctl enable --now apache2
fi

IP=$(hostname -I)
USUARIO=$(whoami)
HOSTNAME=$(hostname)
FECHA=$(date)

cat > /var/www/html/index.html <<HTML_EOF
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<title>Mi primera instancia EC2</title>
</head>
<body>
<h1>Bienvenidos a AWS</h1>
<h1>IP: $IP</h1>
<h1>Usuario: $USUARIO</h1>
<h1>Hostname: $HOSTNAME</h1>
<h1>Fecha: $FECHA</h1>
</body>
</html>
HTML_EOF
USER_DATA

  tags = {
    Name = "Instancia-elb-as - ${count.index + 1}"
  }
}

#Crear ELB
resource "aws_lb" "mi_elb" {
  name = "mi-elb-terraform"
  //false:balanceador publico, true: balanceador privado
  internal = false
  load_balancer_type = "application"
  ip_address_type = "ipv4"
  security_groups = [aws_security_group.mi_sg_elb.id]
  subnets = [ "subnet-0d4f37377d3a1265d", 
              "subnet-0164e1d13b1e51937", 
              "subnet-0470923f96d258ebc", 
              "subnet-064c9e74973aeed45", 
              "subnet-06f6167003f215da6", 
              "subnet-0eff93f759f9f0ea5"]

              tags = {
                Name = "mi_alb_terraform"
              }
}

#Crear el target group
resource "aws_lb_target_group" "mi_target_group" {
  name     = "mi-target-group-terraform"
  port     = 80 //protocolo con el que se comunica el target group con las instancias
  protocol = "HTTP"
  protocol_version = "HTTP1"
  target_type = "instance" //tipo de target, puede ser instance, ip o lambda
  //VPC donde se encuentra las instancias EC2
  vpc_id   = "vpc-00f3772a96712e32c"
  load_balancing_algorithm_type = "round_robin"
  //Health check
  health_check {
    //habilitar health check
    enabled = true
    //protocolo de health check
    protocol = "HTTP"
    port = 80
    path = "/"
    interval = 30 //tiempo que se demorar para preguntar si la instancia esta saludable
    timeout = 5 //tiempo maximo de espera para la respuesta del health check

      healthy_threshold   = 2 //numero de respuestas correctas para considerar la instancia saludable
      unhealthy_threshold = 2 //numero de respuestas incorrectas para considerar la instancia no saludable
      matcher = "200"
  }
      tags = {
        Name = "mi_target_group_terraform"
      }
      
}

//Asociar las instancias EC2 al target group
resource "aws_lb_target_group_attachment" "mi_target_group_attachment" {
  count            = var.cantidad_instancias
  //identificador ARN del target group
  target_group_arn = aws_lb_target_group.mi_target_group.arn 
  //identificador de la instancia EC2 que se va a asociar al target group
  target_id        = aws_instance.mi_instancia_ec2[count.index].id
  //puerto donde esta escuchando la instancia EC2  
  port             = 80
}

//Crear el listener del ALB
resource "aws_lb_listener" "mi_listener" {
  //identificador ARN del load balancer
  load_balancer_arn = aws_lb.mi_elb.arn
  //puerto donde escucha el listener
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mi_target_group.arn
  }
}


