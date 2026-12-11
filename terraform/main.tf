
data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

resource "aws_dynamodb_table" "surveys" {
  name         = "${var.project_name}-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "survey_id"

  attribute {
    name = "survey_id"
    type = "S"
  }
  tags = {
    Name        = "${var.project_name}-${var.environment}"
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}


# IAM role for AWS Lambda
resource "aws_iam_role" "lambda_execution_role" {
  name = "${var.project_name}-${var.environment}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "lambda.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}

# Allow Lambda to write logs to CloudWatch
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role = aws_iam_role.lambda_execution_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Allow Lambda to access only our survey table
resource "aws_iam_role_policy" "lambda_dynamodb" {
  name = "${var.project_name}-${var.environment}-dynamodb-policy"
  role = aws_iam_role.lambda_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "dynamodb:PutItem",
          "dynamodb:GetItem",
          "dynamodb:Scan",
          "dynamodb:DeleteItem"
        ]

        Resource = aws_dynamodb_table.surveys.arn
      }
    ]
  })
}


# --------------------------------------------------
# AWS Lambda Function: Create Survey
# --------------------------------------------------

resource "aws_lambda_function" "create_survey" {
  function_name = "${var.project_name}-${var.environment}-create-survey"

  filename         = "../backend/create_survey/create_survey.zip"
  source_code_hash = filebase64sha256("../backend/create_survey/create_survey.zip")

  role    = aws_iam_role.lambda_execution_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.11"

  memory_size = 128
  timeout     = 10

  environment {
    variables = {
      SURVEYS_TABLE = aws_dynamodb_table.surveys.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy.lambda_dynamodb
  ]

  tags = {
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}


# --------------------------------------------------
# AWS Lambda Function: Get Surveys
# --------------------------------------------------

resource "aws_lambda_function" "get_surveys" {
  function_name = "${var.project_name}-${var.environment}-get-surveys"

  filename         = "../backend/get_surveys/get_surveys.zip"
  source_code_hash = filebase64sha256("../backend/get_surveys/get_surveys.zip")

  role    = aws_iam_role.lambda_execution_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.11"

  memory_size = 128
  timeout     = 10

  environment {
    variables = {
      SURVEYS_TABLE = aws_dynamodb_table.surveys.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy.lambda_dynamodb
  ]

  tags = {
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}


# --------------------------------------------------
# AWS Lambda Function: Delete Survey
# --------------------------------------------------

resource "aws_lambda_function" "delete_survey" {
  function_name = "${var.project_name}-${var.environment}-delete-survey"

  filename         = "../backend/delete_survey/delete_survey.zip"
  source_code_hash = filebase64sha256("../backend/delete_survey/delete_survey.zip")

  role    = aws_iam_role.lambda_execution_role.arn
  handler = "lambda_function.lambda_handler"
  runtime = "python3.11"

  memory_size = 128
  timeout     = 10

  environment {
    variables = {
      SURVEYS_TABLE = aws_dynamodb_table.surveys.name
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy.lambda_dynamodb
  ]

  tags = {
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}

# --------------------------------------------------
# API Gateway: HTTP API
# --------------------------------------------------

resource "aws_apigatewayv2_api" "survey_api" {
  name          = "${var.project_name}-${var.environment}-api"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["*"]

    allow_methods = [
      "GET",
      "POST",
      "DELETE",
      "OPTIONS"
    ]

    allow_headers = ["Content-Type"]

    max_age = 300
  }

  tags = {
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}

# --------------------------------------------------
# API Gateway Lambda Integrations
# --------------------------------------------------

resource "aws_apigatewayv2_integration" "create_survey" {
  api_id                 = aws_apigatewayv2_api.survey_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.create_survey.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "get_surveys" {
  api_id                 = aws_apigatewayv2_api.survey_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.get_surveys.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "delete_survey" {
  api_id                 = aws_apigatewayv2_api.survey_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.delete_survey.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# --------------------------------------------------
# API Gateway Routes
# --------------------------------------------------

resource "aws_apigatewayv2_route" "create_survey" {
  api_id    = aws_apigatewayv2_api.survey_api.id
  route_key = "POST /surveys"
  target    = "integrations/${aws_apigatewayv2_integration.create_survey.id}"
}

resource "aws_apigatewayv2_route" "get_surveys" {
  api_id    = aws_apigatewayv2_api.survey_api.id
  route_key = "GET /surveys"
  target    = "integrations/${aws_apigatewayv2_integration.get_surveys.id}"
}

resource "aws_apigatewayv2_route" "delete_survey" {
  api_id    = aws_apigatewayv2_api.survey_api.id
  route_key = "DELETE /surveys/{survey_id}"
  target    = "integrations/${aws_apigatewayv2_integration.delete_survey.id}"
}

# --------------------------------------------------
# API Gateway Stage
# --------------------------------------------------

resource "aws_apigatewayv2_stage" "survey_stage" {
  api_id      = aws_apigatewayv2_api.survey_api.id
  name        = "$default"
  auto_deploy = true

  tags = {
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}

# --------------------------------------------------
# Allow API Gateway to Invoke Lambda Functions
# --------------------------------------------------

resource "aws_lambda_permission" "api_create_survey" {
  statement_id  = "AllowAPIGatewayInvokeCreateSurvey"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.create_survey.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.survey_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_get_surveys" {
  statement_id  = "AllowAPIGatewayInvokeGetSurveys"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_surveys.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.survey_api.execution_arn}/*/*"
}

resource "aws_lambda_permission" "api_delete_survey" {
  statement_id  = "AllowAPIGatewayInvokeDeleteSurvey"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.delete_survey.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.survey_api.execution_arn}/*/*"
}



# --------------------------------------------------
# Amazon S3: Frontend Hosting
# --------------------------------------------------

resource "aws_s3_bucket" "frontend" {
  bucket = "${var.project_name}-${var.environment}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-${var.environment}-frontend"
    Environment = var.environment
    Project     = "Serverless Survey Application"
  }
}

# Enable static website hosting
resource "aws_s3_bucket_website_configuration" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  index_document {
    suffix = "index.html"
  }
}

# Configure bucket ownership
resource "aws_s3_bucket_ownership_controls" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Allow public website access at bucket level
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Allow visitors to read frontend files
resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "PublicReadForWebsite"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.frontend.arn}/*"
      }
    ]
  })

  depends_on = [
    aws_s3_bucket_public_access_block.frontend
  ]
}


