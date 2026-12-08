output "product_image_s3_bucket" {
  description = "S3 bucket name for product media."
  value       = aws_s3_bucket.product_media.bucket
}

output "product_image_s3_region" {
  description = "AWS region containing the product-media bucket."
  value       = var.aws_region
}

output "product_image_s3_endpoint" {
  description = "Regional S3 API endpoint. The backend can normally leave its endpoint variable empty and use the AWS SDK default."
  value       = "https://s3.${var.aws_region}.amazonaws.com"
}

output "product_image_s3_bucket_arn" {
  description = "S3 bucket ARN."
  value       = aws_s3_bucket.product_media.arn
}

output "backend_upload_policy_arn" {
  description = "IAM policy attached to the backend runtime role for upload and object verification."
  value       = aws_iam_policy.backend_upload.arn
}

output "backend_delete_policy_arn" {
  description = "IAM policy ARN for the optional dedicated deletion role."
  value       = try(aws_iam_policy.backend_delete[0].arn, null)
}

output "imagekit_ownership_proof_key" {
  description = "Exact ownership proof key created for ImageKit, if configured."
  value       = try(aws_s3_object.imagekit_ownership_proof[0].key, null)
}
