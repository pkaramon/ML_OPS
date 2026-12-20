variable "bucket_name_prefix" {
  description = "Prefix of the bucket name, followed by the region and the random suffix"
  type        = string
}

variable "region" {
  description = "AWS region of the bucket, used in its name and outputs; the bucket itself is created in the region of the aws provider passed to the module"
  type        = string
}

variable "random_suffix" {
  description = "Random string appended to the bucket name to make it globally unique"
  type        = string
}

variable "lifecycle_days" {
  description = "Number of days after which objects are moved to the lifecycle storage class"
  type        = number
  default     = 90
}

variable "lifecycle_storage_class" {
  description = "Storage class that objects are moved to after lifecycle_days"
  type        = string
  default     = "GLACIER"
}
