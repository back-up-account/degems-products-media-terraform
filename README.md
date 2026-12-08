# DeGems product-media S3 infrastructure

This Terraform root creates a private S3 bucket for DeGems product media,
configures browser CORS for presigned `PUT` uploads, grants the existing
backend runtime role narrowly scoped upload/object-verification permissions,
and grants ImageKit read-only access using ImageKit's documented AWS account.

## Architecture

1. Admin UI requests an upload authorization from the DeGems backend.
2. Backend authenticates/authorizes the admin, validates file type and size,
   generates a unique object key, and returns a short-lived presigned S3 `PUT`.
3. Browser uploads directly to the private S3 bucket. The browser receives no
   AWS credentials.
4. Backend verifies the object (for example with `HeadObject`) before storing
   the object key and metadata in PostgreSQL.
5. Storefront reads an ImageKit delivery URL derived from the stored object key.
6. ImageKit reads the original object from S3; it has no write/delete access.

Customers must not receive S3 URLs as public image URLs. Store object keys or
stable ImageKit URLs in PostgreSQL; do not persist temporary presigned S3 URLs.

## Important deployment dependency

`backend_upload_role_name` must already exist. This configuration attaches an
S3 policy; it intentionally does not invent a trust policy. The trust policy
depends on the actual backend compute platform:

- ECS Fargate: task role (not the task execution role)
- EC2: instance profile role
- EKS: workload identity / IRSA role
- Non-AWS VPS: use a deliberate federation/assume-role design where possible;
  avoid long-lived IAM user keys if possible

Do not deploy the backend role attachment until the role name is confirmed.

## ImageKit setup

1. In ImageKit, add an Amazon S3 external storage origin.
2. Enter the bucket name and `/` as the bucket folder if all prefixes should be
   available.
3. Select IAM Role authentication.
4. Copy the exact ownership-proof object key shown in the dashboard.
5. Set `imagekit_ownership_proof_key` to that exact key in `terraform.tfvars`.
6. Apply Terraform. The empty object and bucket policy allow ImageKit to verify
   ownership and read objects.
7. Save the origin in ImageKit and configure the URL endpoint in the backend.

ImageKit's documented AWS account principal is
`arn:aws:iam::674898232578:root`. ImageKit requires `s3:ListBucket`,
`s3:GetObject`, and `s3:GetObjectVersion`. This configuration uses SSE-S3
(AES256), so no customer-managed KMS key permission is required.

## Environment variables

```dotenv
PRODUCT_IMAGE_S3_BUCKET=<terraform output>
PRODUCT_IMAGE_S3_REGION=<terraform output>
PRODUCT_IMAGE_S3_ENDPOINT=
PRODUCT_IMAGE_S3_ACCESS_KEY_ID=
PRODUCT_IMAGE_S3_SECRET_ACCESS_KEY=
PRODUCT_IMAGE_S3_FORCE_PATH_STYLE=false
IMAGEKIT_URL_ENDPOINT=https://ik.imagekit.io/<your_imagekit_id>
```

For AWS-hosted production, leave the access-key variables empty and let the
AWS SDK use the attached runtime role. For local development, use an AWS
profile/SSO session through the normal AWS credential chain. Only support
explicit access-key variables if the backend has a deliberate local-development
requirement; never put them in frontend variables.

`PRODUCT_IMAGE_S3_ENDPOINT` can normally remain empty with the standard AWS
SDK. The Terraform output is available for an application that explicitly
requires an endpoint.

## Backend implementation contract

- Generate keys server-side; do not accept arbitrary bucket/key paths from the
  browser.
- Use approved prefixes: `products/`, `categories/`, `brands/`, `banners/`.
- Authorize the admin before issuing a URL.
- Validate MIME type, file size, and extension/content consistency.
- Sign the expected content type if the browser sends it; send the same
  content type during the PUT.
- Use short-lived presigned URLs.
- Verify the object after upload before associating it with a product.
- Handle expired URLs, failed uploads, retries, and orphan cleanup.
- Keep AWS SDK credentials server-side only.
- Do not use the ImageKit private API key in the browser.
- If multipart uploads are implemented later, add only the multipart actions
  actually required and test abort/cleanup behavior.

## Deploy

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with real values.
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
terraform output
```

Use a remote, encrypted Terraform state backend with locking for team/production
use. This root intentionally does not create its own state backend because that
backend must exist before Terraform can use it.

## Versioning and deletion

Versioning is enabled. `s3:DeleteObject` creates a delete marker; it does not
permanently remove prior versions. This configuration deliberately does not
grant `s3:DeleteObjectVersion`. Add a reviewed lifecycle retention policy if
you want noncurrent versions expired automatically.

## Before production

- Use a globally unique bucket name.
- Replace localhost CORS with exact production admin origins.
- Confirm the backend runtime role and its trust relationship.
- Configure remote Terraform state and locking.
- Enable CloudTrail data events or suitable S3 data-access logging if required
  by your audit/compliance needs.
- Set application upload size/type limits and rate limits.
- Test upload, verification, ImageKit delivery, deletion, and recovery.
