resource "aws_s3_bucket" "product_media" {
  bucket        = var.bucket_name
  force_destroy = var.force_destroy
}

resource "aws_s3_bucket_ownership_controls" "product_media" {
  bucket = aws_s3_bucket.product_media.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "product_media" {
  bucket = aws_s3_bucket.product_media.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "product_media" {
  bucket = aws_s3_bucket.product_media.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }

    bucket_key_enabled = false
  }
}

# ImageKit requires an empty object at the exact key it displays during
# IAM-role origin setup. Do not invent or transform this key.
resource "aws_s3_object" "imagekit_ownership_proof" {
  count = var.imagekit_ownership_proof_key == null ? 0 : 1

  bucket  = aws_s3_bucket.product_media.id
  key     = var.imagekit_ownership_proof_key
  content = ""
}
