variable "ssh_user" {
  type        = string
  description = "SSH user for the VPS"
  default     = "ubuntu"
}

variable "ssh_private_key" {
  type        = string
  description = "Conteúdo da chave SSH privada (não o caminho do arquivo)"
  sensitive   = true
}

variable "ssh_host" {
  type      = string
  sensitive = true
}
