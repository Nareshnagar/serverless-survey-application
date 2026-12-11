output "dynamodb_table_name" {
  description = "Name of the survey DynamoDB table"
  value       = aws_dynamodb_table.surveys.name
}

output "dynamodb_table_arn" {
  description = "ARN of the survey DynamoDB table"
  value       = aws_dynamodb_table.surveys.arn
}