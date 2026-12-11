\# Serverless Survey Application on AWS



A cloud-native serverless survey management application built using \*\*AWS, Python, Terraform, JavaScript and GitHub Actions\*\*.



The application allows users to create, view and delete surveys through a responsive web interface. Its backend uses AWS Lambda and API Gateway, while DynamoDB provides persistent data storage. Terraform manages the AWS infrastructure, and GitHub Actions automates frontend deployment using AWS OIDC authentication.



\## Project Overview



\*\*Project type:\*\* Cloud \& DevOps  

\*\*Cloud provider:\*\* Amazon Web Services  

\*\*Region:\*\* Asia Pacific (Mumbai) — `ap-south-1`  

\*\*Infrastructure as Code:\*\* Terraform  

\*\*CI/CD:\*\* GitHub Actions with AWS OIDC



\## Architecture



```mermaid

flowchart TD

&#x20;   A\[User / Web Browser] --> B\[Amazon S3 Static Website]

&#x20;   B --> C\[HTML CSS JavaScript]

&#x20;   C --> D\[Amazon API Gateway]

&#x20;   D --> E\[Create Survey Lambda]

&#x20;   D --> F\[Get Surveys Lambda]

&#x20;   D --> G\[Delete Survey Lambda]

&#x20;   E --> H\[(Amazon DynamoDB)]

&#x20;   F --> H

&#x20;   G --> H

&#x20;   I\[GitHub Repository] --> J\[GitHub Actions]

&#x20;   J --> K\[AWS IAM OIDC Role]

&#x20;   K --> B

&#x20;   L\[Terraform] --> M\[AWS Infrastructure]

&#x20;   M --> D

&#x20;   M --> E

&#x20;   M --> F

&#x20;   M --> G

&#x20;   M --> H

&#x20;   M --> B

```



\## AWS Services Used



| AWS Service | Purpose |

|---|---|

| Amazon S3 | Static frontend hosting |

| AWS Lambda | Serverless backend functions |

| Amazon API Gateway | HTTP API endpoints |

| Amazon DynamoDB | Survey data storage |

| AWS IAM | Roles and access permissions |

| Terraform | Infrastructure provisioning |

| GitHub Actions | Automated frontend deployment |

| AWS OIDC | Secure GitHub-to-AWS authentication |



\## Application Features



\- Create surveys with titles, descriptions and questions.

\- Retrieve and display surveys.

\- Delete existing surveys.

\- REST API integration with AWS API Gateway.

\- Persistent storage using DynamoDB.

\- Responsive frontend using HTML, CSS and JavaScript.

\- Serverless architecture without managing application servers.



\## API Endpoints



\*\*Base URL:\*\*



`https://5tnmtuwny5.execute-api.ap-south-1.amazonaws.com`



| Method | Endpoint | Function |

|---|---|---|

| POST | `/surveys` | Create a survey |

| GET | `/surveys` | Retrieve surveys |

| DELETE | `/surveys/{survey\_id}` | Delete a survey |



\## Technology Stack



\- \*\*Cloud:\*\* AWS

\- \*\*Infrastructure as Code:\*\* Terraform

\- \*\*Programming:\*\* Python

\- \*\*Frontend:\*\* HTML, CSS, JavaScript

\- \*\*Database:\*\* DynamoDB

\- \*\*API:\*\* API Gateway

\- \*\*Serverless Compute:\*\* AWS Lambda

\- \*\*Version Control:\*\* Git and GitHub

\- \*\*CI/CD:\*\* GitHub Actions

\- \*\*Authentication:\*\* AWS IAM OIDC



\## Repository Structure



```text

serverless-survey-application/

│

├── .github/

│   └── workflows/

│       └── deploy.yml

│

├── backend/

│   ├── create\_survey/

│   ├── get\_surveys/

│   └── delete\_survey/

│

├── frontend/

│   ├── index.html

│   ├── script.js

│   └── style.css

│

├── terraform/

│   ├── main.tf

│   ├── providers.tf

│   ├── variables.tf

│   ├── outputs.tf

│   └── .terraform.lock.hcl

│

├── tests/

│   └── test\_lambda\_functions.py

│

├── requirements.txt

├── .gitignore

└── README.md

```



\## Local Testing



Run the Python unit tests:



```powershell

py -m unittest discover -s tests -p "test\_\*.py" -v

```



Run the frontend locally:



```powershell

py -m http.server 5500 --directory frontend

```



Open `http://localhost:5500` in your browser.



\## Infrastructure Deployment



Requirements:



\- AWS CLI configured with an authorized AWS identity.

\- Terraform installed.

\- Python installed.

\- Git installed.



Initialize Terraform:



```powershell

cd terraform

terraform init

```



Review infrastructure changes:



```powershell

terraform plan

```



Apply infrastructure configuration:



```powershell

terraform apply

```



\*\*Important:\*\* The current deployment uses local Terraform state, which is excluded from Git. Preserve and securely back up the existing state file. Do not run `terraform apply` from a fresh clone against the existing AWS resources without first configuring or importing the correct state.



\## CI/CD Pipeline



GitHub Actions automates frontend deployment to Amazon S3.



Pipeline stages:



1\. Developer pushes frontend changes to GitHub.

2\. GitHub Actions starts the deployment workflow.

3\. GitHub authenticates with AWS using OIDC.

4\. AWS provides temporary credentials through an IAM role.

5\. Frontend files are synchronized with the S3 bucket.



Deployment command:



```bash

aws s3 sync ./frontend s3://YOUR-FRONTEND-BUCKET/ --delete

```



The deployment role is restricted to the project repository's `main` branch and the frontend S3 bucket.



Automated Python testing is planned as the next CI/CD enhancement.



\## Live Application



\- \*\*Frontend:\*\* http://serverless-survey-dev-365916940421.s3-website.ap-south-1.amazonaws.com

\- \*\*API:\*\* https://5tnmtuwny5.execute-api.ap-south-1.amazonaws.com

\- \*\*GitHub:\*\* https://github.com/Nareshnagar/serverless-survey-application



\## Screenshots



Add screenshots of the following in a `screenshots/` directory:



1\. Application homepage.

2\. Survey creation and survey list.

3\. Successful AWS deployment in GitHub Actions.

4\. Terraform infrastructure deployment.



\## Learning Outcomes



\- Implemented a serverless application using AWS services.

\- Provisioned cloud infrastructure using Terraform.

\- Developed Python-based Lambda functions.

\- Integrated API Gateway with DynamoDB.

\- Configured IAM permissions and OIDC authentication.

\- Implemented GitHub Actions-based CI/CD.

\- Tested application functionality through unit tests and API integration.



\## Author



\*\*Naresh Nagar\*\*



GitHub: https://github.com/Nareshnagar





