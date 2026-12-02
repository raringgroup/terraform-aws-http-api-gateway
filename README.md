# terraform-aws-http-api-gateway

Terraform module to deploy an [Amazon API Gateway v2](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api.html) (HTTP or WebSocket) API on AWS, with its stage, deployment, authorizers, integrations, routes, models, VPC links and custom domain.

Part of the [Raring Group](https://github.com/raringgroup) Terraform module library.

## Resources

| Resource | File | Driven by |
|----------|------|-----------|
| `aws_apigatewayv2_api` | `api-gateway.tf` | `protocol_type`, `cors_configuration`, ... |
| `aws_apigatewayv2_stage` | `api-gateway.tf` | `stage_name`, `default_route_settings`, `route_settings` |
| `aws_apigatewayv2_deployment` | `api-gateway.tf` | created when `enable_auto_deploy` is false |
| `aws_apigatewayv2_authorizer` | `authorizers.tf` | `authorizers` |
| `aws_apigatewayv2_integration` | `integrations.tf` | `integrations` |
| `aws_apigatewayv2_integration_response` | `integrations.tf` | `integration_responses` (WebSocket) |
| `aws_apigatewayv2_vpc_link` | `integrations.tf` | `vpc_links` |
| `aws_apigatewayv2_model` | `routes.tf` | `models` |
| `aws_apigatewayv2_route` | `routes.tf` | `routes` |
| `aws_apigatewayv2_route_response` | `routes.tf` | `route_responses` (WebSocket) |
| `aws_apigatewayv2_domain_name` | `domain.tf` | `dns_name`, `domain_routing_mode` |
| `aws_apigatewayv2_api_mapping` | `domain.tf` | `api_mapping_key` |
| `aws_apigatewayv2_routing_rule` | `domain.tf` | `routing_rules` |

Routing rules send requests for the custom domain to a **REST API** stage, by base path or header. They do not target this module's HTTP API.

## Usage

```hcl
module "http_api" {
  source = "git::https://github.com/raringgroup/terraform-aws-http-api-gateway.git?ref=v0.1.0"

  context = module.context.self

  description                  = "Orders API"
  protocol_type                = "HTTP"
  api_version                  = "1.0.0"
  disable_execute_api_endpoint = false
  fail_on_warnings             = false
  route_selection_expression   = "$request.method $request.path"
  api_key_selection_expression = null
  cors_configuration           = null

  stage_name                        = "$default"
  enable_auto_deploy                = true
  stage_variables                   = {}
  default_route_settings            = null
  route_settings                    = {}
  access_logging_enabled            = true
  access_log_format                 = "$context.requestId $context.status"
  cloudwatch_logs_retention_in_days = 7

  authorizers = {}
  integrations = {
    backend = {
      type                   = "AWS_PROXY"
      method                 = "POST"
      uri                    = module.lambda.invoke_arn
      payload_format_version = "2.0"
    }
  }
  routes = {
    "ANY /{proxy+}" = { integration_key = "backend" }
  }

  models                = {}
  route_responses       = {}
  integration_responses = {}
  vpc_links             = {}

  dns_name               = ""
  acm_certificate_arn    = ""
  domain_routing_mode    = "API_MAPPING_ONLY"
  api_mapping_key        = null
  routing_rules          = {}
  route53_zone_ids       = []
  route53_zone_ids_count = 0
}
```

The module has no variable defaults, so every input is passed. Naming and tagging come from [`terraform-null-context`](https://github.com/raringgroup/terraform-null-context). Add `_context.tf` to the calling configuration and pass `context = module.context.self`.

## Requirements

| Name | Version |
|------|---------|
| terraform | `>= 1.3.0` |
| aws | `>= 6.29.0` (routing rules and `routing_mode`) |

## Examples

Each example is self-contained and calls the module with `source = "../../"`.

| Example | Scenario |
|---------|----------|
| [`complete`](examples/complete) | HTTP API with a proxy integration, JWT authorizer, throttling and access logs. |

## Inputs and outputs

See `_variables.tf` and `_outputs.tf` for all inputs and outputs.

## Versioning

Releases follow semantic versioning and are tagged `vX.Y.Z`. Pin `?ref=` to a tag.

## Contributing

Work happens on `develop` through feature branches and pull requests. See the Raring Group gitflow standards.

## License

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

Derived from [cloudposse/terraform-aws-api-gateway](https://github.com/cloudposse/terraform-aws-api-gateway), Copyright Cloud Posse, LLC, under Apache-2.0. `_context.tf` is derived from [cloudposse/terraform-null-label](https://github.com/cloudposse/terraform-null-label), Copyright 2017-2020 Cloud Posse, LLC, under Apache-2.0.
