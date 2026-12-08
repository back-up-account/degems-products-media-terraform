variable "aws_region" {
  description = "AWS region where the product-media bucket is created."
  type        = string
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name. Use a name owned by your AWS account."
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "S3 bucket names must be between 3 and 63 characters."
  }
}

variable "environment" {
  description = "Deployment environment, such as dev, staging, or production."
  type        = string
}

variable "backend_upload_role_name" {
  description = "Name of the existing IAM role assumed by the DeGems backend runtime."
  type        = string
}

variable "backend_delete_role_name" {
  description = "Optional existing role for a separate media-deletion worker. Leave null if deletion is not implemented or uses the upload role."
  type        = string
  default     = null
  nullable    = true
}

variable "allowed_origins" {
  description = "Exact browser origins allowed to send presigned PUT uploads. Add only the admin application origins."
  type        = list(string)

  validation {
    condition     = length(var.allowed_origins) > 0 && alltrue([for origin in var.allowed_origins : !strcontains(origin, "*")])
    error_message = "Specify one or more exact origins; wildcard origins are not permitted."
  }
}

variable "imagekit_ownership_proof_key" {
  description = "Exact ownership-proof object key copied from the ImageKit dashboard, including the .well-known/... path. Null until ImageKit provides it."
  type        = string
  default     = null
  nullable    = true
}

variable "force_destroy" {
  description = "Keep false for production so Terraform cannot empty a bucket before deleting it."
  type        = bool
  default     = false
}
