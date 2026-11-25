#configuracion del provedor de AWS
provider "aws" {
  region = var.region
}

#creamos el security group efs
resource "aws_security_group" "mi_sg_efs-14" {
    name = "mi-security-group-efs" #nombre del security group
    description = "Security group para mi instancia de Terraform con efs" #descripcion del security group
    vpc_id = "vpc-00f3772a96712e32c" 

}


#creamos el security group
resource "aws_security_group" "mi_sg_efs_instancias-14" {
    name = "mi-security-group-instancias" #nombre del security group
    description = "Security group para mi instancia de Terraform para instancia con efs" #descripcion del security group
    vpc_id = "vpc-00f3772a96712e32c" 

}
#REGLAS PARA LA INSTANCIA
#Regla de entrada SG Instancia
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
    from_port = 22
    to_port = 22
    ip_protocol = "tcp"
    cidr_ipv4 = ["0.0.0.0/0"]
}

#Reglas de salida SG Instancias
resource "aws_vpc_security_group_egress_rule" "salida_efs" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
    from_port = 2049
    to_port = 2049
    ip_protocol = "tcp"
    #Destino
    referenced_security_group_id = aws_security_group.mi_sg_efs-14.id
}

#Salida internet all trafic
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
    ip_protocol = "-1"
    cidr_ipv4 = ["0.0.0.0/0"]
}

#REGLAS PARA EFS
#Regla de entrada
resource "aws_vpc_security_group_ingress_rule" "entrada_efs" {
    security_group_id = aws_security_group.mi_sg_efs-14.id
    from_port = 2049
    to_port = 2049
    ip_protocol = "tcp"
    #Destino
    referenced_security_group_id = aws_security_group.mi_sg_efs_instancias-14.id
}





#declaracion de los recursos de AWS
#resource "aws_instance" "mi_instancia_efs" {
 #   ami = var.ami_id #id de la imagen de la instancia
  #  instance_type = var.tipo_instancia #tipo de instancia
   # key_name = var.nombre_llaves #nombre de la clave para acceder a la instancia
    #count = var.cantidad_instancias #cantidad de instancias a crear
    #tags = {
     #   Name = "Mi Instancia EFS - ${count.index + 1}" #etiqueta para identificar la instancia
    #}
    #vpc_security_group_ids = [aws_security_group_instancias.mi_sg_efs_instancias.id] #asignamos el security group a la instancia
    
#}

