#configuracion del provedor de AWS
provider "aws" {
  region = var.region
}

#creamos el security group efs
resource "aws_security_group" "mi_sg_efs-15" {
    name = "mi-security-group-efs" #nombre del security group
    description = "Security group para mi instancia de Terraform con efs" #descripcion del security group
    vpc_id = "vpc-00f3772a96712e32c" 

}


#creamos el security group
resource "aws_security_group" "mi_sg_efs_instancias-15" {
    name = "mi-security-group-instancias-15" #nombre del security group
    description = "Security group para mi instancia de Terraform para instancia con efs" #descripcion del security group
    vpc_id = "vpc-00f3772a96712e32c" 

}
#REGLAS PARA LA INSTANCIA
#Regla de entrada SG Instancia
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-15.id
    from_port = 22
    to_port = 22
    ip_protocol = "tcp"
    cidr_ipv4 = "0.0.0.0/0"
}

#Reglas de salida SG Instancias
resource "aws_vpc_security_group_egress_rule" "salida_efs" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-15.id
    from_port = 2049
    to_port = 2049
    ip_protocol = "tcp"
    #Destino
    referenced_security_group_id = aws_security_group.mi_sg_efs-15.id
}

#Salida internet all trafic
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
    security_group_id = aws_security_group.mi_sg_efs_instancias-15.id
    ip_protocol = "-1"
    cidr_ipv4 = "0.0.0.0/0"
}

#REGLAS PARA EFS
#Regla de entrada
resource "aws_vpc_security_group_ingress_rule" "entrada_efs" {
    security_group_id = aws_security_group.mi_sg_efs-15.id
    from_port = 2049
    to_port = 2049
    ip_protocol = "tcp"
    #Destino
    referenced_security_group_id = aws_security_group.mi_sg_efs_instancias-15.id
}

resource "aws_efs_file_system" "efs" {
    creation_token = "efs-taller-as"
    encrypted = true

    tags = {
        Name = "efs-taller12-as"
    }
}

#Crear el mount target para EFS
resource "aws_efs_mount_target" "efs_mount_target" {
    file_system_id = aws_efs_file_system.efs.id
    subnet_id = aws_instance.mi_instancia_efs[0].subnet_id
    security_groups = [aws_security_group.mi_sg_efs-15.id]
}

#declaracion de los recursos de AWS
resource "aws_instance" "mi_instancia_efs" {
    ami = var.ami_id
    instance_type = var.tipo_instancia
    key_name = var.nombre_llaves
    count = var.cantidad_instancias

    tags = {
        Name = "Mi Instancia EFS - ${count.index + 1}"
    }

    vpc_security_group_ids = [aws_security_group.mi_sg_efs_instancias-15.id]
}

