variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "ap-south-1"
}

variable "vpc_name" {
  description = "The name of the VPC to create"
  type        = string
  default     = "eks-vpc"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "eks_cluster_name" {
  description = "The name of the EKS cluster to create"
  type        = string
  default     = "eks-cluster"
}

variable "sg_name" {
  description = "The name of the security group to create"
  type        = string
  default     = "aws-eks-sg"
}