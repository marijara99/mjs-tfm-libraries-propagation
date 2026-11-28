output "bucket_name" {
  description = "Name of the bucket, where execution writes config.js"
  value       = aws_s3_bucket.this.id
}

output "url" {
  description = "URL of the web, also the origin the API allows with CORS"
  value       = "http://${aws_s3_bucket_website_configuration.this.website_endpoint}"
}
