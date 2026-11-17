variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "proyecto" {
  description = "Nombre base para todos los recursos"
  type        = string
  default     = "final-nube"
}

# ---------- GitHub ----------
variable "github_repo" {
  description = "Repositorio de GitHub en formato usuario/repositorio"
  type        = string
}

variable "rama" {
  description = "Rama que dispara el pipeline"
  type        = string
  default     = "main"
}

variable "conexion_nombre" {
  description = "Nombre de la conexión de GitHub creada en infra/conexion"
  type        = string
  default     = "github-final-nube"
}

# ---------- Dominio (Spaceship) ----------
variable "dominio" {
  description = "Dominio registrado en Spaceship, ej: midominio.com"
  type        = string
}

variable "subdominio" {
  description = "Subdominio que apunta al ALB, ej: nube -> nube.midominio.com"
  type        = string
  default     = "nube"
}

variable "usar_https" {
  description = "Crea certificado ACM y listener HTTPS (redirige HTTP a HTTPS)"
  type        = bool
  default     = true
}

variable "shell" {
  description = "Intérprete para los scripts de DNS. En Windows: powershell. En Linux/Mac: pwsh"
  type        = list(string)
  default     = ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command"]
}

# ---------- ECS ----------
variable "tareas_minimas" {
  type    = number
  default = 2
}

variable "tareas_deseadas" {
  type    = number
  default = 2
}

variable "tareas_maximas" {
  type    = number
  default = 4
}
