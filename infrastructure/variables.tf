variable "dd_api_key" {
  description = "Datadog API Key for the Lambda function to send metrics and logs"
  type        = string
  default = "your_datadog_api_key_here"
}

variable "aws_access_key_id" {
  description = "AWS Access Key ID for Terraform to authenticate with AWS"
  type        = string
  default = "your_aws_access_key_id_here"
}

variable "aws_secret_access_key" {
  description = "AWS Secret Access Key for Terraform to authenticate with AWS"
  type        = string
  default = "your_aws_secret_access_key_here"
}