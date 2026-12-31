# Lab 11: CI/CD with GitHub Actions and AWS Lambda

The lab was done on a personal AWS account, so the workflow doesn't use `AWS_SESSION_TOKEN`, and the Lambda function runs with its own role, `lab11-lambda-role`, instead of `LabRole`.

## Hello World workflow

![Log of the `Print Hello World` step](screenshots/hello_world_run.jpg)

## Exercise 1

AWS CLI and the ECR repository:

```text
$ aws sts get-caller-identity --query Arn --output text
arn:aws:iam::766932388550:user/User
$ aws ecr describe-repositories --repository-names sentiment-app-onnx \
    --region us-east-1 --query 'repositories[].repositoryUri' --output text
766932388550.dkr.ecr.us-east-1.amazonaws.com/sentiment-app-onnx
```

Tests run locally:

```text
$ uv run pytest tests/
============================= test session starts ==============================
platform darwin -- Python 3.12.12, pytest-9.2.0, pluggy-1.7.0
rootdir: /Users/piotrkaramon/studies/ML_OPS/lab11
configfile: pyproject.toml
plugins: anyio-4.16.0, huggingface_hub-2.8.0
collected 4 items

tests/test_app.py ....                                                   [100%]

============================== 4 passed in 0.21s ===============================
```

![AWS keys saved as repository secrets](screenshots/ex1_github_secrets.jpg)

![Commit with the ruff fixes](screenshots/ex1_ruff_commit.jpg)

## Exercise 2

![`ruff check` and `pytest` passing in the `integration` job](screenshots/ex2_ruff_and_pytest.jpg)

## Exercise 3

![Steps of the `deployment` job](screenshots/ex3_deployment_job.jpg)

![Images in ECR tagged with the commit SHA](screenshots/ex3_ecr_images.jpg)

## Exercise 4

![`sam deploy` with the created stack and the API URL](screenshots/ex4_sam_deploy.jpg)

## Exercise 5

![Green run of the whole workflow](screenshots/ex5_green_run.jpg)

The total time of over 3 hours is almost all waiting for a runner during a GitHub Actions incident. The two jobs took under 4 minutes.

![Prediction returned by the deployed API](screenshots/ex5_curl.png)
