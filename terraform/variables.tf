variable "kubeconfig_path" {
  description = "Path to kubeconfig file (defaults to ~/.kube/config)"
  type        = string
  default     = "~/.kube/config"
}

variable "release_name" {
  description = "Helm release name"
  type        = string
  default     = "my-startup"
}

variable "namespace" {
  description = "Kubernetes namespace to install into"
  type        = string
  default     = "default"
}

variable "image_repository" {
  description = "Image repository to use for the chart (e.g. startup or ghcr.io/you/startup)"
  type        = string
  default     = "startup"
}

variable "image_tag" {
  description = "Image tag to use"
  type        = string
  default     = "latest"
}
