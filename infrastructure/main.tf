resource "aws_iam_role" "lambda_role" {
    name = "datadog_lambda_execution_role"
    assume_role_policy = jsonencode({
        Version = "2012-10-17",
        Statement = [
            {
                Action = "sts:AssumeRole",
                Effect = "Allow",
                Principal = {
                    Service = "lambda.amazonaws.com"
                }
            }
        ]
    })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
    role       = aws_iam_role.lambda_role.name
    policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

data "archive_file" "lambda_zip" {
    type        = "zip"
    source_file  = "${path.module}/lambda_function.py"
    output_path = "${path.module}/lambda_function.zip"
}

resource "aws_lambda_function" "order_processor" {
    filename      = data.archive_file.lambda_zip.output_path
    function_name = "datadog_lambda_function"
    role          = aws_iam_role.lambda_role.arn
    handler       = "lambda_function.lambda_handler"
    runtime       = "python3.12"
    
    layers       = [
        "arn:aws:lambda:eu-west-1:464622532012:layer:Datadog-Python312:93"
    ]

    environment {
      variables = {
        DD_SITE = "datadoghq.com"
        DD_API_KEY = var.dd_api_key
        DD_SERVICE = "order-service"
        DD_ENV = "dev"
        DD_VERSION = "1.0.0"
        DD_LOGS_INJECTION = "true"
      }
    }
}

resource "aws_apigatewayv2_api" "http_api" {
    name          = "order_http_api"
    protocol_type = "HTTP"
}

resource "aws_apigatewayv2_stage" "api_stage" {
    api_id      = aws_apigatewayv2_api.http_api.id
    name        = "prod"
    auto_deploy = true
}

resource "aws_apigatewayv2_integration" "labda_integration" {
    api_id           = aws_apigatewayv2_api.http_api.id
    integration_type = "AWS_PROXY"
    integration_uri  = aws_lambda_function.order_processor.invoke_arn
}

resource "aws_apigatewayv2_route" "api_route" {
    api_id    = aws_apigatewayv2_api.http_api.id
    route_key = "POST /orders"
    target    = "integrations/${aws_apigatewayv2_integration.labda_integration.id}"
}

resource "aws_lambda_permission" "apigw_permission" {
    statement_id  = "AllowExecutionFromAPIGateway"
    action        = "lambda:InvokeFunction"
    function_name = aws_lambda_function.order_processor.function_name
    principal     = "apigateway.amazonaws.com"
    source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}

output "base_url" {
    value = aws_apigatewayv2_api.http_api.api_endpoint
}