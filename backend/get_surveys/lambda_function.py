
import json
import os

import boto3


# Connect to DynamoDB
dynamodb = boto3.resource("dynamodb")

TABLE_NAME = os.environ.get(
    "SURVEYS_TABLE",
    "serverless-survey-dev"
)

table = dynamodb.Table(TABLE_NAME)


def response(status_code, body):
    """Return an API Gateway-compatible JSON response."""
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Headers": "Content-Type",
            "Access-Control-Allow-Methods": "GET,POST,DELETE,OPTIONS"
        },
        "body": json.dumps(body)
    }


def lambda_handler(event, context):
    """Retrieve surveys from DynamoDB."""

    try:
        result = table.scan()

        surveys = result.get("Items", [])

        # Handle pagination if more results are available
        while "LastEvaluatedKey" in result:
            result = table.scan(
                ExclusiveStartKey=result["LastEvaluatedKey"]
            )
            surveys.extend(result.get("Items", []))

        return response(200, {
            "message": "Surveys retrieved successfully",
            "count": len(surveys),
            "surveys": surveys
        })

    except Exception as error:
        print(f"Error retrieving surveys: {str(error)}")
        return response(500, {"error": "Internal server error"})
