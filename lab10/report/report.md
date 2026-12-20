# Lab 10: Infrastructure as Code with Terraform

Code: [`lab10/` in github.com/pkaramon/ML_OPS](https://github.com/pkaramon/ML_OPS/tree/main/lab10)

## GitHub repository and Exercise 1

![`terraform apply` with the GitHub provider](screenshots/github_apply.png)

![Repository created by Terraform](screenshots/github_repository.png)

## Remote state

![`terraform apply` with the S3 backend](screenshots/remote_state_apply.png)

![State file in the S3 bucket](screenshots/remote_state_tfstate_in_s3.png)

![Contents of the state file](screenshots/remote_state_tfstate_contents.png)

## Aliases

Creating S3 buckets with Terraform didn't work on AWS Academy (error below), so the S3 parts (aliases, Exercises 2 and 3) were done on a personal AWS account.

![`terraform apply` on AWS Academy fails with 403](screenshots/aliases_academy_403.png)

![`terraform apply` on the personal account](screenshots/aliases_apply.png)

![Buckets in us-east-1 and us-west-2](screenshots/aliases_buckets.png)

## Exercise 2

![`terraform apply` with the outputs](screenshots/ex2_apply.png)

![Buckets in us-east-1 and us-west-2](screenshots/ex2_buckets.png)

![Lifecycle and replication rules of the us-east-1 bucket](screenshots/ex2_lifecycle_replication.png)

## Exercise 3

![`terraform apply` with the module](screenshots/ex3_apply.png)

![Buckets in us-east-1 and us-west-2](screenshots/ex3_buckets.png)

![Lifecycle and replication rules of the us-east-1 bucket](screenshots/ex3_lifecycle_replication.png)
