terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

############################
# Identity
############################

data "aws_caller_identity" "current" {}

############################
# IAM Trust Policy
############################

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

############################
# IAM Role - Lambda 1 (S3 Trigger)
############################

resource "aws_iam_role" "lambda1_role" {
  name               = "${var.lambda1_name}-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "lambda1_basic" {
  role       = aws_iam_role.lambda1_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda1_s3" {
  role       = aws_iam_role.lambda1_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_iam_role_policy_attachment" "lambda1_sql" {
  role       = aws_iam_role.lambda1_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRDSFullAccess"
}

############################
# IAM Role - Lambda 2 (SQS Trigger)
############################

resource "aws_iam_role" "lambda2_role" {
  name               = "${var.lambda2_name}-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "lambda2_basic" {
  role       = aws_iam_role.lambda2_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda2_dynamo" {
  role       = aws_iam_role.lambda2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda2_ses" {
  role       = aws_iam_role.lambda2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSESFullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda2_lambda_full" {
  role       = aws_iam_role.lambda2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSLambda_FullAccess"
}

############################
# Lambda Functions
############################

resource "aws_lambda_function" "lambda1" {
  function_name = var.lambda1_name
  role          = aws_iam_role.lambda1_role.arn
  runtime       = "python3.12"
  handler       = "index.handler"

  filename         = "lambda1.zip"
  source_code_hash = filebase64sha256("lambda1.zip")
}

resource "aws_lambda_function" "lambda2" {
  function_name = var.lambda2_name
  role          = aws_iam_role.lambda2_role.arn
  runtime       = "python3.12"
  handler       = "index.handler"

  filename         = "lambda2.zip"
  source_code_hash = filebase64sha256("lambda2.zip")
}

############################
# S3 → Lambda Trigger
############################

resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda1.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::${var.bucket_name}"
}

resource "aws_s3_bucket_notification" "s3_trigger" {
  bucket = var.bucket_name

  lambda_function {
    lambda_function_arn = aws_lambda_function.lambda1.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.allow_s3]
}

############################
# SQS → Lambda Trigger
############################

resource "aws_lambda_event_source_mapping" "sqs_trigger" {
  event_source_arn = "arn:aws:sqs:${var.region}:${data.aws_caller_identity.current.account_id}:${var.queue_name}"
  function_name    = aws_lambda_function.lambda2.arn
  batch_size       = 10
  enabled          = true
}
