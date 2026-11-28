## WEB FILES AND THEIR CONTENT TYPES

locals {
  files = {
    "index.html" = "text/html"
    "app.js"     = "text/javascript"
    "styles.css" = "text/css"
  }
}

## BUCKET THAT HOSTS THE WEB

resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = true
}

## WEB FILES, UPLOADED AGAIN WHEN THEY CHANGE

resource "aws_s3_object" "files" {
  for_each = local.files

  bucket        = aws_s3_bucket.this.id
  key           = each.key
  source        = "${var.source_dir}/${each.key}"
  etag          = filemd5("${var.source_dir}/${each.key}")
  content_type  = each.value
  cache_control = "no-cache"
}

## STATIC WEBSITE HOSTING

resource "aws_s3_bucket_website_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  index_document {
    suffix = "index.html"
  }
}

## PUBLIC ACCESS: ALLOWED ONLY THROUGH THE BUCKET POLICY

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

## BUCKET POLICY: ANYONE CAN READ THE FILES

data "aws_iam_policy_document" "public_read" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.this.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }
}

resource "aws_s3_bucket_policy" "public_read" {
  bucket     = aws_s3_bucket.this.id
  policy     = data.aws_iam_policy_document.public_read.json
  depends_on = [aws_s3_bucket_public_access_block.this]
}
