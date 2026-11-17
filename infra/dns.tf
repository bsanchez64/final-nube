# DNS en Spaceship (proveedor externo, sin Route 53).
# Spaceship no tiene proveedor oficial de Terraform, así que los registros se
# crean y borran llamando su API con un script de PowerShell.

locals {
  fqdn   = "${var.subdominio}.${var.dominio}"
  script = "${path.module}/scripts/spaceship-dns.ps1"
}

# ---------- Certificado HTTPS (ACM) ----------
resource "aws_acm_certificate" "app" {
  count             = var.usar_https ? 1 : 0
  domain_name       = local.fqdn
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

locals {
  validacion = var.usar_https ? one(aws_acm_certificate.app[0].domain_validation_options) : null
}

# Registro CNAME que pide ACM para validar que el dominio es nuestro
resource "terraform_data" "dns_validacion" {
  count = var.usar_https ? 1 : 0

  input = {
    shell   = var.shell
    script  = local.script
    dominio = var.dominio
    nombre  = trimsuffix(trimsuffix(local.validacion.resource_record_name, "."), ".${var.dominio}")
    destino = trimsuffix(local.validacion.resource_record_value, ".")
  }

  provisioner "local-exec" {
    interpreter = self.input.shell
    command     = "& '${self.input.script}' -Accion guardar -Dominio '${self.input.dominio}' -Nombre '${self.input.nombre}' -Destino '${self.input.destino}'"
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = self.input.shell
    command     = "& '${self.input.script}' -Accion borrar -Dominio '${self.input.dominio}' -Nombre '${self.input.nombre}' -Destino '${self.input.destino}'"
  }
}

resource "aws_acm_certificate_validation" "app" {
  count           = var.usar_https ? 1 : 0
  certificate_arn = aws_acm_certificate.app[0].arn

  timeouts {
    create = "20m"
  }

  depends_on = [terraform_data.dns_validacion]
}

# ---------- Subdominio -> ALB ----------
resource "terraform_data" "dns_app" {
  input = {
    shell   = var.shell
    script  = local.script
    dominio = var.dominio
    nombre  = var.subdominio
    destino = aws_lb.app.dns_name
  }

  provisioner "local-exec" {
    interpreter = self.input.shell
    command     = "& '${self.input.script}' -Accion guardar -Dominio '${self.input.dominio}' -Nombre '${self.input.nombre}' -Destino '${self.input.destino}'"
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = self.input.shell
    command     = "& '${self.input.script}' -Accion borrar -Dominio '${self.input.dominio}' -Nombre '${self.input.nombre}' -Destino '${self.input.destino}'"
  }
}
