variable "tg_api_key" {}
variable "tg_network" {}
variable "vpc_name" {
  description = "Name of the VPC to be created"
  type        = string
  default     = "AWS-TG-VPC"
}

variable "subnet_name" {
  description = "Name of the Main Subnet to be created"
  type        = string
  default     = "AWS-TG-Subnet-Main"

}


variable "gateway_name" {
  description = "Name of the Internet Gateway to be created"
  type        = string
  default     = "AWS-TG-Gateway"
}

