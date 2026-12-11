
import json
import os
import uuid
from datetime import datetime, timezone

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
    """Create and save a new survey."""

    try:
        # Read the incoming API request
        body = event.get("body")

        if isinstance(body, str):
            survey_data = json.loads(body)
        elif isinstance(body, dict):
            survey_data = body
        else:
            return response(400, {"error": "Request body is required"})

        # Validate required field
        title = survey_data.get("title")

        if not isinstance(title, str) or not title.strip():
            return response(400, {"error": "Survey title is required"})

        # Generate survey information
        survey = {
            "survey_id": str(uuid.uuid4()),
            "title": title.strip(),
            "description": survey_data.get("description", ""),
            "questions": survey_data.get("questions", []),
            "created_at": datetime.now(timezone.utc).isoformat()
        }

        # Save survey in DynamoDB
        table.put_item(Item=survey)

        return response(201, {
            "message": "Survey created successfully",
            "survey": survey
        })

    except json.JSONDecodeError:
        return response(400, {"error": "Invalid JSON request body"})

    except Exception as error:
        print(f"Error creating survey: {str(error)}")
        return response(500, {"error": "Internal server error"})
