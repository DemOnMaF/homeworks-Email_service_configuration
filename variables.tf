variable "folder_id" {
  description = "Yandex Cloud folder ID"
  type        = string
  default     = ""
}

variable "zone" {
  description = "Yandex Cloud availability zone"
  type        = string
  default     = "ru-central1-a"
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "image_id" {
  description = "Ubuntu 24.04 image ID"
  type        = string
  default     = ""
}