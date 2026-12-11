
import importlib.util
import json
import unittest
from pathlib import Path
from unittest.mock import Mock, patch


PROJECT_ROOT = Path(__file__).resolve().parents[1]


def load_lambda(function_name):
    """Load a Lambda module with a mocked DynamoDB connection."""

    file_path = (
        PROJECT_ROOT
        / "backend"
        / function_name
        / "lambda_function.py"
    )

    table = Mock()

    with patch("boto3.resource") as mock_resource:
        mock_resource.return_value.Table.return_value = table

        spec = importlib.util.spec_from_file_location(
            function_name, file_path
        )

        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)

    return module, table


class TestCreateSurvey(unittest.TestCase):

    def setUp(self):
        self.module, self.table = load_lambda("create_survey")

    def test_create_survey_success(self):
        event = {
            "body": json.dumps({
                "title": "AWS DevOps Survey",
                "description": "Learning AWS",
                "questions": ["What is Terraform?"]
            })
        }

        result = self.module.lambda_handler(event, None)
        body = json.loads(result["body"])

        self.assertEqual(result["statusCode"], 201)
        self.assertEqual(body["survey"]["title"], "AWS DevOps Survey")
        self.table.put_item.assert_called_once()

    def test_create_survey_without_title(self):
        event = {
            "body": json.dumps({
                "description": "Missing title"
            })
        }

        result = self.module.lambda_handler(event, None)

        self.assertEqual(result["statusCode"], 400)
        self.table.put_item.assert_not_called()


class TestGetSurveys(unittest.TestCase):

    def setUp(self):
        self.module, self.table = load_lambda("get_surveys")

    def test_get_surveys_success(self):
        self.table.scan.return_value = {
            "Items": [
                {"survey_id": "101", "title": "Survey One"}
            ]
        }

        result = self.module.lambda_handler({}, None)
        body = json.loads(result["body"])

        self.assertEqual(result["statusCode"], 200)
        self.assertEqual(body["count"], 1)
        self.assertEqual(body["surveys"][0]["title"], "Survey One")

    def test_get_surveys_pagination(self):
        self.table.scan.side_effect = [
            {
                "Items": [{"survey_id": "101", "title": "First"}],
                "LastEvaluatedKey": {"survey_id": "101"}
            },
            {
                "Items": [{"survey_id": "102", "title": "Second"}]
            }
        ]

        result = self.module.lambda_handler({}, None)
        body = json.loads(result["body"])

        self.assertEqual(result["statusCode"], 200)
        self.assertEqual(body["count"], 2)
        self.assertEqual(self.table.scan.call_count, 2)


class TestDeleteSurvey(unittest.TestCase):

    def setUp(self):
        self.module, self.table = load_lambda("delete_survey")

    def test_delete_existing_survey(self):
        self.table.delete_item.return_value = {
            "Attributes": {
                "survey_id": "101",
                "title": "Test Survey"
            }
        }

        event = {
            "pathParameters": {
                "survey_id": "101"
            }
        }

        result = self.module.lambda_handler(event, None)

        self.assertEqual(result["statusCode"], 200)
        self.table.delete_item.assert_called_once_with(
            Key={"survey_id": "101"},
            ReturnValues="ALL_OLD"
        )

    def test_delete_missing_survey_id(self):
        result = self.module.lambda_handler({}, None)

        self.assertEqual(result["statusCode"], 400)
        self.table.delete_item.assert_not_called()

    def test_delete_nonexistent_survey(self):
        self.table.delete_item.return_value = {}

        event = {
            "pathParameters": {
                "survey_id": "999"
            }
        }

        result = self.module.lambda_handler(event, None)

        self.assertEqual(result["statusCode"], 404)


if __name__ == "__main__":
    unittest.main(verbosity=2)

