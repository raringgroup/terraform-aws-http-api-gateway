## ----------------------------------------------------------------------------
## Copyright 2026 Raring Group LLC
##
## Licensed under the Apache License, Version 2.0 (the "License");
## you may not use this file except in compliance with the License.
## You may obtain a copy of the License at
##
##     http://www.apache.org/licenses/LICENSE-2.0
##
## Unless required by applicable law or agreed to in writing, software
## distributed under the License is distributed on an "AS IS" BASIS,
## WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
## See the License for the specific language governing permissions and
## limitations under the License.
## ----------------------------------------------------------------------------
##
##  api-gateway.tf
##
##  The API, its stage, the deployment and the access log group.
## ----------------------------------------------------------------------------

## API
resource "aws_apigatewayv2_api" "this" {
  count = module.context.enabled ? 1 : 0

  name                         = module.context.id
  protocol_type                = var.protocol_type
  description                  = var.description
  version                      = var.api_version
  disable_execute_api_endpoint = var.disable_execute_api_endpoint
  fail_on_warnings             = var.fail_on_warnings
  route_selection_expression   = var.route_selection_expression
  api_key_selection_expression = var.api_key_selection_expression
  tags                         = module.context.tags

  dynamic "cors_configuration" {
    for_each = var.cors_configuration == null ? [] : [var.cors_configuration]
    content {
      allow_credentials = cors_configuration.value.allow_credentials
      allow_headers     = cors_configuration.value.allow_headers
      allow_methods     = cors_configuration.value.allow_methods
      allow_origins     = cors_configuration.value.allow_origins
      expose_headers    = cors_configuration.value.expose_headers
      max_age           = cors_configuration.value.max_age
    }
  }
}

locals {
  api_id = one(aws_apigatewayv2_api.this[*].id)
}


## Stage
resource "aws_apigatewayv2_stage" "this" {
  count = module.context.enabled ? 1 : 0

  api_id          = local.api_id
  name            = var.stage_name
  auto_deploy     = var.enable_auto_deploy
  deployment_id   = var.enable_auto_deploy ? null : one(aws_apigatewayv2_deployment.this[*].id)
  description     = var.description
  stage_variables = var.stage_variables
  tags            = module.context.tags

  dynamic "access_log_settings" {
    for_each = var.access_logging_enabled ? [true] : []
    content {
      destination_arn = one(aws_cloudwatch_log_group.this[*].arn)
      format          = var.access_log_format
    }
  }

  dynamic "default_route_settings" {
    for_each = var.default_route_settings == null ? [] : [var.default_route_settings]
    content {
      data_trace_enabled       = default_route_settings.value.data_trace_enabled
      detailed_metrics_enabled = default_route_settings.value.detailed_metrics_enabled
      logging_level            = default_route_settings.value.logging_level
      throttling_burst_limit   = default_route_settings.value.throttling_burst_limit
      throttling_rate_limit    = default_route_settings.value.throttling_rate_limit
    }
  }

  dynamic "route_settings" {
    for_each = var.route_settings
    content {
      route_key                = route_settings.key
      data_trace_enabled       = route_settings.value.data_trace_enabled
      detailed_metrics_enabled = route_settings.value.detailed_metrics_enabled
      logging_level            = route_settings.value.logging_level
      throttling_burst_limit   = route_settings.value.throttling_burst_limit
      throttling_rate_limit    = route_settings.value.throttling_rate_limit
    }
  }

  depends_on = [aws_apigatewayv2_route.this]
}

resource "aws_cloudwatch_log_group" "this" {
  count = module.context.enabled && var.access_logging_enabled ? 1 : 0

  name              = "/aws/vendedlogs/apigateway/${module.context.id}"
  retention_in_days = var.cloudwatch_logs_retention_in_days
  tags              = module.context.tags
}


## Deployment
## Created when auto deploy is off. The triggers redeploy the API when any route, integration, authorizer, model or response changes.
resource "aws_apigatewayv2_deployment" "this" {
  count = module.context.enabled && !var.enable_auto_deploy ? 1 : 0

  api_id      = local.api_id
  description = var.description
  triggers = {
    redeployment = sha1(jsonencode([
      aws_apigatewayv2_authorizer.this,
      aws_apigatewayv2_integration.this,
      aws_apigatewayv2_integration_response.this,
      aws_apigatewayv2_model.this,
      aws_apigatewayv2_route.this,
      aws_apigatewayv2_route_response.this,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}
