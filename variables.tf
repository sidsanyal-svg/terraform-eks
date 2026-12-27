variable "kubernetes_version" {
  description = "Kubernetes version"
  default     = 1.37
}

variable "vpc_cidr" {
  description = "default CIDR range of the VPC"
  default     = "10.0.0.0/16"
}

variable "aws_region" {
  description = "aws region"
  default     = "us-west-1"
}