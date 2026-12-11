
import json
import os

import boto3
from botocore.exceptions import ClientError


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
    """Delete a survey using its survey ID."""

    try:
        # Read survey ID from API Gateway path parameters
        path_parameters = event.get("pathParameters") or {}
        survey_id = path_parameters.get("survey_id")

        if not survey_id:
            return response(400, {
                "error": "Survey ID is required"
            })

        # Delete the survey from DynamoDB
        result = table.delete_item(
            Key={"survey_id": survey_id},
            ReturnValues="ALL_OLD"
        )

        # Check whether a survey actually existed
        if "Attributes" not in result:
            return response(404, {
                "error": "Survey not found"
            })

        return response(200, {
            "message": "Survey deleted successfully",
            "survey_id": survey_id
        })

    except ClientError as error:
        print(f"DynamoDB error: {str(error)}")
        return response(500, {
            "error": "Database operation failed"
        })

    except Exception as error:
        print(f"Unexpected error: {str(error)}")
        return response(500, {
            "error": "Internal server error"
        })
