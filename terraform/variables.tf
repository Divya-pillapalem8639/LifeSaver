
variable "vpc_cidr" {
  description = "CIDR block for the LifeSaver VPC"
  type        = string
  default     = "10.0.0.0/16"
}


variable "availability_zones" {
  description = "Availability Zones for LifeSaver"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}
