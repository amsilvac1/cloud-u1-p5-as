#Region donde se desplegará los recursos de AWS
variable "region" {
  description = "The AWS region"
  type = string
  default = "us-east-1"
}

variable "ami_id" {
  description = "ID de la AMI"
  type = string
  default = "ami-03131b864b200af53"
}

variable "tipo_instancia" {
  description = "Tipo de instancia"
  type = string
  default = "t2.medium"
}

variable "nombre_llaves" {
  description = "Nombre de la llave para acceder a la instancia"
  type = string
  default = "mi-primera-llaves-as"
}

variable "cantidad_instancias" {
    description = "Cantidad de instancias a crear"
    type = number
    default = 3
}