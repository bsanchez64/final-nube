# Conexión de AWS con GitHub (CodeConnections).
# Se aplica UNA sola vez y no se destruye con el resto.
# AWS la crea en estado "Pendiente": hay que autorizarla una vez en la consola
# (Herramientas para desarrolladores > Configuración > Conexiones > Actualizar conexión pendiente).

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_codestarconnections_connection" "github" {
  name          = "github-final-nube"
  provider_type = "GitHub"
}

output "conexion_arn" {
  value = aws_codestarconnections_connection.github.arn
}

output "estado" {
  value = aws_codestarconnections_connection.github.connection_status
}
