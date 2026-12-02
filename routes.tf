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
##  routes.tf
##
##  Routes, route responses and models.
## ----------------------------------------------------------------------------

## Models
resource "aws_apigatewayv2_model" "this" {
  for_each = module.context.enabled ? var.models : {}

  api_id       = local.api_id
  name         = each.key
  content_type = each.value.content_type
  schema       = each.value.schema
  description  = each.value.description
}


## Routes
## The key of each entry is the route key, for example "GET /pets" or "$default".
locals {
  route_authorizers = {
    for key, route in var.routes : key => route.authorizer_key == null ? null : var.authorizers[route.authorizer_key]
  }
}

resource "aws_apigatewayv2_route" "this" {
  for_each = module.context.enabled ? var.routes : {}

  api_id                              = local.api_id
  route_key                           = each.key
  target                              = "integrations/${aws_apigatewayv2_integration.this[each.value.integration_key].id}"
  api_key_required                    = each.value.api_key_required
  authorization_scopes                = each.value.authorization_scopes
  authorization_type                  = local.route_authorizers[each.key] == null ? null : (local.route_authorizers[each.key].type == "REQUEST" ? "CUSTOM" : local.route_authorizers[each.key].type)
  authorizer_id                       = each.value.authorizer_key == null ? null : aws_apigatewayv2_authorizer.this[each.value.authorizer_key].id
  model_selection_expression          = each.value.model_selection_expression
  operation_name                      = each.value.operation_name
  request_models                      = each.value.request_models
  route_response_selection_expression = each.value.route_response_selection_expression

  dynamic "request_parameter" {
    for_each = each.value.request_parameters == null ? {} : each.value.request_parameters
    content {
      request_parameter_key = request_parameter.key
      required              = request_parameter.value
    }
  }

  depends_on = [aws_apigatewayv2_model.this]
}


## Route Responses
resource "aws_apigatewayv2_route_response" "this" {
  for_each = module.context.enabled ? var.route_responses : {}

  api_id                     = local.api_id
  route_id                   = aws_apigatewayv2_route.this[each.value.route_key].id
  route_response_key         = each.value.route_response_key
  model_selection_expression = each.value.model_selection_expression
  response_models            = each.value.response_models

  depends_on = [aws_apigatewayv2_model.this]
}
