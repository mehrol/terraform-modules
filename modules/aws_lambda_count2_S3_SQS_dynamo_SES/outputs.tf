output "lambda1_arn" {
  value = aws_lambda_function.lambda1.arn
}

output "lambda2_arn" {
  value = aws_lambda_function.lambda2.arn
}

# output "sqs_queue_url" {
#   value = aws_sqs_queue.queue.url
# }

# output "bucket_name" {
#   value = aws_s3_bucket.source_bucket.bucket
# }

# output "table_name" {
#   value = aws_dynamodb_table.table.name
# }
