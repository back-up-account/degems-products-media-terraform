resource "aws_s3_bucket_public_access_block" "product_media" {
  bucket = aws_s3_bucket.product_media.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_cors_configuration" "product_media" {
  bucket = aws_s3_bucket.product_media.id

  cors_rule {
    allowed_methods = ["PUT"]
    allowed_origins = var.allowed_origins
    allowed_headers = ["*"]
    expose_headers  = ["ETag", "x-amz-version-id"]
    max_age_seconds = 3600
  }
}

data "aws_iam_policy_document" "imagekit_read" {
  statement {
    sid    = "ImageKitListBucket"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::674898232578:root"]
    }

    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.product_media.arn]
  }

  statement {
    sid    = "ImageKitReadObjects"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::674898232578:root"]
    }

    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion"
    ]

    resources = ["${aws_s3_bucket.product_media.arn}/*"]
  }
}

data "aws_iam_policy_document" "product_media_bucket" {
  source_policy_documents = [data.aws_iam_policy_document.imagekit_read.json]

  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.product_media.arn,
      "${aws_s3_bucket.product_media.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "product_media" {
  bucket = aws_s3_bucket.product_media.id
  policy = data.aws_iam_policy_document.product_media_bucket.json

  depends_on = [
    aws_s3_bucket_public_access_block.product_media
  ]
}
