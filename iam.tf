# This policy is attached to the IAM role already used by the backend runtime.
# PutObject permits the backend to create presigned PUT URLs.
# GetObject is included because HeadObject (used to verify an uploaded object)
# is authorized by s3:GetObject.
data "aws_iam_policy_document" "backend_upload" {
  statement {
    sid    = "UploadAndVerifyProductMedia"
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject"
    ]

    resources = [
      "${aws_s3_bucket.product_media.arn}/products/*",
      "${aws_s3_bucket.product_media.arn}/categories/*",
      "${aws_s3_bucket.product_media.arn}/brands/*",
      "${aws_s3_bucket.product_media.arn}/banners/*"
    ]
  }
}

resource "aws_iam_policy" "backend_upload" {
  name        = "degems-${var.environment}-product-media-upload"
  description = "Allow DeGems backend to create presigned uploads and verify media objects."
  policy      = data.aws_iam_policy_document.backend_upload.json
}

resource "aws_iam_role_policy_attachment" "backend_upload" {
  role       = var.backend_upload_role_name
  policy_arn = aws_iam_policy.backend_upload.arn
}

# Optional separate worker role. If the same backend role performs deletion,
# attach this policy to that role only after confirming the application needs it.
data "aws_iam_policy_document" "backend_delete" {
  statement {
    sid    = "DeleteProductMedia"
    effect = "Allow"

    actions = ["s3:DeleteObject"]

    resources = [
      "${aws_s3_bucket.product_media.arn}/products/*",
      "${aws_s3_bucket.product_media.arn}/categories/*",
      "${aws_s3_bucket.product_media.arn}/brands/*",
      "${aws_s3_bucket.product_media.arn}/banners/*"
    ]
  }
}

resource "aws_iam_policy" "backend_delete" {
  count = var.backend_delete_role_name == null ? 0 : 1

  name        = "degems-${var.environment}-product-media-delete"
  description = "Allow the dedicated DeGems media cleanup role to delete media objects."
  policy      = data.aws_iam_policy_document.backend_delete.json
}

resource "aws_iam_role_policy_attachment" "backend_delete" {
  count = var.backend_delete_role_name == null ? 0 : 1

  role       = var.backend_delete_role_name
  policy_arn = aws_iam_policy.backend_delete[0].arn
}
