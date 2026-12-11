
output "aws_account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "aws_caller_arn" {
  description = "Authenticated AWS identity"
  value       = data.aws_caller_identity.current.arn
}

output "aws_region" {
  description = "AWS region"
  value       = data.aws_region.current.region
}

output "lambda_execution_role_arn" {
  description = "IAM execution role ARN for Lambda"
  value       = aws_iam_role.lambda_execution_role.arn
}


output "create_survey_lambda_name" {
  description = "Create Survey Lambda function name"
  value       = aws_lambda_function.create_survey.function_name
}

output "get_surveys_lambda_name" {
  description = "Get Surveys Lambda function name"
  value       = aws_lambda_function.get_surveys.function_name
}

output "delete_survey_lambda_name" {
  description = "Delete Survey Lambda function name"
  value       = aws_lambda_function.delete_survey.function_name
}
output "api_endpoint" {
  description = "Base URL of the Serverless Survey HTTP API"
  value       = aws_apigatewayv2_api.survey_api.api_endpoint
}


output "frontend_bucket_name" {
  description = "S3 bucket hosting the frontend"
  value       = aws_s3_bucket.frontend.bucket
}

output "frontend_website_url" {
  description = "S3 static website endpoint"
  value       = "http://${aws_s3_bucket_website_configuration.frontend.website_endpoint}"
}
