# Lab 9: Cloud deployment on AWS

## Exercise 1

![ECR repository arxiv-search with the v1 image](screenshots/ex1_ecr_repository_v1.png)

### Why is it better to push every release under a new tag (`v1`, `v2`) than to overwrite one tag such as `latest`?

`latest` doesn't show which code a task runs. A redeploy that only changes an environment variable pulls whatever `latest` is at that moment, which may be new, untested code. Going back is also harder, because the old image has lost its tag. With `v1`, `v2` each task definition revision points to one image, so rolling back is mostly a matter of switching the service to the previous revision.

## Exercise 2

Task definition `arxiv-search:1` (JSON tab):

```json
{
  "taskDefinitionArn": "arn:aws:ecs:us-east-1:976262025893:task-definition/arxiv-search:1",
  "containerDefinitions": [
    {
      "name": "app",
      "image": "976262025893.dkr.ecr.us-east-1.amazonaws.com/arxiv-search:v1",
      "cpu": 0,
      "portMappings": [
        {
          "containerPort": 8000,
          "hostPort": 8000,
          "protocol": "tcp",
          "name": "app-8000-tcp",
          "appProtocol": "http"
        }
      ],
      "essential": true,
      "environment": [
        {
          "name": "INDEX_URI",
          "value": "s3://arxiv-search-index-976262025893/index/index.parquet"
        }
      ],
      "environmentFiles": [],
      "mountPoints": [],
      "volumesFrom": [],
      "ulimits": [],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/arxiv-search",
          "awslogs-create-group": "true",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        },
        "secretOptions": []
      },
      "systemControls": []
    }
  ],
  "family": "arxiv-search",
  "taskRoleArn": "arn:aws:iam::976262025893:role/LabRole",
  "executionRoleArn": "arn:aws:iam::976262025893:role/LabRole",
  "networkMode": "awsvpc",
  "revision": 1,
  "volumes": [],
  "status": "ACTIVE",
  "requiresAttributes": [
    { "name": "com.amazonaws.ecs.capability.logging-driver.awslogs" },
    { "name": "ecs.capability.execution-role-awslogs" },
    { "name": "com.amazonaws.ecs.capability.ecr-auth" },
    { "name": "com.amazonaws.ecs.capability.docker-remote-api.1.19" },
    { "name": "com.amazonaws.ecs.capability.task-iam-role" },
    { "name": "ecs.capability.execution-role-ecr-pull" },
    { "name": "com.amazonaws.ecs.capability.docker-remote-api.1.18" },
    { "name": "ecs.capability.task-eni" },
    { "name": "com.amazonaws.ecs.capability.docker-remote-api.1.29" }
  ],
  "placementConstraints": [],
  "compatibilities": ["EC2", "MANAGED_INSTANCES", "FARGATE"],
  "runtimePlatform": {
    "cpuArchitecture": "X86_64",
    "operatingSystemFamily": "LINUX"
  },
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "512",
  "memory": "1024",
  "registeredAt": "2026-12-13T00:07:57.383Z",
  "registeredBy": "arn:aws:sts::976262025893:assumed-role/voclabs/user5793765=415271@student.agh.edu.pl",
  "enableFaultInjection": false,
  "tags": []
}
```

### Which role does ECS use to pull the image, and which one does our code use to download the index?

ECS uses the task execution role to pull the image from ECR (and to send the logs to CloudWatch). Our code uses the task role: boto3 gets its temporary credentials and downloads the index from S3. In the Learner Lab both are `LabRole`.

### What would happen to a task whose task role cannot read the bucket?

`download_file` would fail with AccessDenied during startup, so the app would exit before `/health` ever answers. ECS would keep replacing the task, and the deployment circuit breaker would eventually mark the deployment as failed.

## Exercise 3

![Resource map of arxiv-search-vpc](screenshots/ex3_vpc_resource_map.png)

### Which traffic of our app goes through the NAT Gateway?

Only the traffic that the tasks start themselves goes through it, for example downloading the model at startup. Search requests from users come in through the internet gateway to the load balancer, so they don't go through the NAT Gateway.

### Someone learns the private IP address of one of your tasks: what are the two things that stop them from sending a request to it?

First, the task is in a private subnet, with no public address and no route from the internet: the NAT Gateway lets in only the answers to connections the task opened. Second, the `arxiv-search-tasks` security group accepts port 8000 only from the load balancer's security group, so even a machine inside the VPC would be refused.

## Exercise 4

![Target group arxiv-search with two healthy targets](screenshots/ex4_target_group_two_healthy.png)

Search through the load balancer:

```text
$ curl "$ALB/search?q=speculative+decoding&k=3"
{
  "took_ms": 52.96,
  "results": [
    {
      "id": "2610.08678",
      "title": "Secure Speculative Decoding for Large Language Models",
      "url": "https://arxiv.org/abs/2610.08678",
      "published": "2026-10",
      "categories": "cs.CR cs.AI cs.LG",
      "score": 0.6472
    },
    {
      "id": "2602.13836",
      "title": "Speculative Decoding with a Speculative Vocabulary",
      "url": "https://arxiv.org/abs/2602.13836",
      "published": "2026-02",
      "categories": "cs.CL",
      "score": 0.6292
    },
    {
      "id": "2608.08721",
      "title": "LibraSpec: Dynamic Diffusion-Based Speculative Decoding via Marginal-Gain-Driven Optimization",
      "url": "https://arxiv.org/abs/2608.08721",
      "published": "2026-08",
      "categories": "cs.CL cs.AI",
      "score": 0.5821
    }
  ]
}
$ curl "$ALB/version"
{"version":"v1","model":"minishlab/blink-8M@593ed556","papers":76661,"index_built_at":"2026-12-12T23:17:32Z"}
```

Startup times (`startup` events from Logs Insights; the laptop ran the same `v1` image with `--cpus 0.5 --memory 1g`):

- Fargate, 5 task starts: model 0.90–1.02 s, index 4.27–4.50 s, ready 34–39 s after "task started"
- laptop: model 2.56 s, index 1.61 s, `/health` answering 9.6 s after `docker run`

The app itself starts in about 5 s in both places. On Fargate the model downloads faster, but the index takes longer, since it comes from S3 instead of a local disk. The whole Fargate task still needs 35–40 s, probably because AWS first provisions the task with its network interface and pulls the 118 MB image from ECR, which the laptop already has.

### What would happen to a task that needs 70 seconds to start if the health check grace period were 0?

The target group would check the task before the app answers and, after three failed checks 15 seconds apart, mark it unhealthy. ECS would stop it and start a new task, which fails the same way, so the service would never get a healthy task until the circuit breaker stopped the deployment.

## Exercise 5

### How many tasks would 20 users need to keep the CPU at 50%, and what will the policy do with a maximum of 4?

About 18 requests per second in total (20 users, about 0.9 each). One container on the laptop handled about 3 per second at 50% CPU, so 50% would need about 6 tasks. The policy stops at 4, so I expected 4 tasks running above 50%.

The test ran 3 users from 02:24:35, then 20 users from 02:27:50 to 02:46:20.

![Locust charts of the whole test](screenshots/ex5_locust_charts.png)

![CloudWatch: healthy tasks, service CPU and ALB p95 response time, 1-minute period](screenshots/ex5_cloudwatch_graph.png)

### How many tasks did the service run with 20 users, and how long did it take from the start of the 20 users to each new healthy task? Compare it with your prediction.

The service ran 4 tasks, as predicted. They ended up just under 50% CPU instead of above it, probably because a Fargate task handles more requests than my laptop, which runs the x86 image through emulation.

Time after the 20 users started (02:27:50):

- 5:12, desired count 1 → 2
- about 6:25, task 2 healthy
- 7:12, desired count 2 → 4 (the 2 tasks were still at 100% CPU)
- about 8:20, tasks 3 and 4 healthy

Most of the wait seems to come from the alarm: it needs 3 minutes in a row above 50%, and the CPU metric arrives 1–2 minutes late. Starting a task and passing two health checks adds about a minute.

### What were the p95 latencies from Locust, from the ALB and from the app with 20 users? Order them and explain the differences.

Median of the per-minute p95 values with 20 users:

- Locust: 3.15 s with 1 task, 360 ms with 4 tasks
- ALB `TargetResponseTime`: 3.09 s and 270 ms
- app `took_ms` (Logs Insights): 2.99 s and 235 ms

Locust > ALB > app, because each one measures a bigger part of the request. The ALB also counts the network inside the VPC and the time a request waits in the app before the search starts. Locust adds the trip from Kraków to Virginia and back. With one overloaded task all three are about 3 s, because most of the time seems to be spent inside the app: about 16 searches at once share half a CPU.

### Why does scale-in wait much longer than scale-out?

Scale-in needs 15 minutes below 45% CPU, scale-out only 3 minutes above 50%. Removing a task too early is probably the worse mistake: if the traffic comes back, users get slow answers for the 6–8 minutes it takes to add one again, while an extra task running a bit longer costs little. In the test the first task was removed 21 minutes after the load stopped.

## Cleanup

All resources were deleted. Every check prints an empty list:

```text
$ aws ecs list-clusters --query "clusterArns"
[]
$ aws elbv2 describe-load-balancers --query "LoadBalancers[].LoadBalancerName"
[]
$ aws ec2 describe-nat-gateways --filter Name=state,Values=pending,available --query "NatGateways[].NatGatewayId"
[]
$ aws ec2 describe-addresses --query "Addresses[].PublicIp"
[]
$ aws ecr describe-repositories --query "repositories[].repositoryName"
[]
$ aws s3api list-buckets --query "Buckets[?starts_with(Name, 'arxiv-search')].Name"
[]
$ aws logs describe-log-groups --log-group-name-prefix /ecs/arxiv-search --query "logGroups[].logGroupName"
[]
```
