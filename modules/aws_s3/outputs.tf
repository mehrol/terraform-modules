output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.this.bucket
}

output "s3_bucket_region" {
  description = "Region where the S3 bucket is created"
  value       = aws_s3_bucket.this.region
}
