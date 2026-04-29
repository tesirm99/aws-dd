# AWS Lambda Observability: Datadog & DogStatsD Integration

This proyect implements a highly observable serverless microservice architecture using **AWS Lambda**, **Amazon CloudWatch** and **Datadog**. The main goal is to create a proof of concept project and demonstrate full-stack instrumentation of technical and business metrics using the Datadog SDK and structured logging practices.

## Architecture
- **Compute:** AWS Lambda (Python 3.12).
- **Observability:**
    - **Metrics:** DigStatsD via Datadog Lambda Extension (UDP).
    - **Logs:** CloudWatch Logs + Datadog Forwarder (Lambda) via Subscription Filters.
    - **Traceability:** Datadog trace-log correlation using structured JSON metadata.
- **Infrastructure:** Terraform (IaC).
- **Load Generation:** Containerized traffic generator (Docker & Python).

## Technical Implementation

### 1. Instrumentation (Python)
The official Datadog SDK is used to emit metrics asynchronoushly, ensuring zero impact on the Lambda's execution latency. The following code offers an example of this implementation:
```python
statsd.distribution('order.revenue.value', amount, tags=["env:dev", "service:order-processor"])
```

### 2. Infrastructure as Code (Terraform)
The **Datadog Lambda Extension** and the **AWS Lambda Function** are created and configured via IaC with Terraform. The Datadog Extension is configured as an AWS Layer, allowing for local metric aggregation and asynchronous flushing to Datadog, optimizing both performance and AWS Lambda costs.

### 3. Log Pipeline & Correlation
Logs are emitted in structured JSON format to CloudWatch. A **Datadog Forwarder** function is subscribed to the log groups to ingest, parse and enrich the data automatically within the Datadog platform, enabling seamless log-to-metric correlation.

## Monitoring Dashboard
The Datadog dashboard provides visibility into:
- **Performance:** Invocations per second and system-level error counts.
- **Business KPIs:** Total processed revenue segmented by environment and status.

### Datadog Example Dashboard
<img src="./imgs/DatadogDashboard.png" width="700" height="200">

### Datadog Example Graph
<img src="./imgs/DatadogGraphExample.png" width="700" height="300">

### Datadog Example Logs
<img src="./imgs/DatadogLogsExample.png" width="700" height="300">

## Traffic Generator (Docker)
To populate the dashboards with real-time data I developed a simple script that calls the AWS Lambda Function endpoint with random data over time, simulating real traffic and allowing for a realistic demonstration.

# Usage
In order to test this project it is needed to:
- Create the necessary environment variables in the `infrastructure` folder so Terraform can create and configure the AWS Lambda.
- Create a Datadog account and retrieve the API key.
- Have Docker installed.

Once the infrastructure is created if you want to populate the metrics and logs, you just have to build the script's image and run it in a container:

```bash
docker build -t dd-load-test .
docker run --name dd-load-runner dd-load-test
```