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
##  integrations.tf
##
##  Integrations, integration responses and VPC links.
## ----------------------------------------------------------------------------

## Integrations
resource "aws_apigatewayv2_integration" "this" {
  for_each = module.context.enabled ? var.integrations : {}

  api_id                        = local.api_id
  integration_type              = each.value.type
  connection_type               = each.value.vpc_link_key == null ? "INTERNET" : "VPC_LINK"
  connection_id                 = each.value.vpc_link_key == null ? null : aws_apigatewayv2_vpc_link.this[each.value.vpc_link_key].id
  content_handling_strategy     = each.value.content_handling_strategy
  credentials_arn               = each.value.credentials_arn
  description                   = each.value.description
  integration_method            = each.value.method
  integration_subtype           = each.value.subtype
  integration_uri               = each.value.uri
  passthrough_behavior          = each.value.passthrough_behavior
  payload_format_version        = each.value.payload_format_version
  request_parameters            = each.value.request_parameters
  request_templates             = each.value.request_templates
  template_selection_expression = each.value.template_selection_expression
  timeout_milliseconds          = each.value.timeout_milliseconds

  dynamic "response_parameters" {
    for_each = each.value.response_parameters == null ? [] : each.value.response_parameters
    content {
      status_code = response_parameters.value.status_code
      mappings    = response_parameters.value.mappings
    }
  }

  dynamic "tls_config" {
    for_each = each.value.tls_config == null ? [] : [each.value.tls_config]
    content {
      server_name_to_verify = tls_config.value.server_name_to_verify
    }
  }
}


## Integration Responses
resource "aws_apigatewayv2_integration_response" "this" {
  for_each = module.context.enabled ? var.integration_responses : {}

  api_id                        = local.api_id
  integration_id                = aws_apigatewayv2_integration.this[each.value.integration_key].id
  integration_response_key      = each.value.integration_response_key
  content_handling_strategy     = each.value.content_handling_strategy
  response_templates            = each.value.response_templates
  template_selection_expression = each.value.template_selection_expression
}


## VPC Links
resource "aws_apigatewayv2_vpc_link" "this" {
  for_each = module.context.enabled ? var.vpc_links : {}

  name               = each.key
  security_group_ids = [module.vpc_link_security_group[each.key].id]
  subnet_ids         = each.value.subnet_ids
  tags               = module.context.tags
}

module "vpc_link_security_group" {
  for_each = module.context.enabled ? var.vpc_links : {}
  source   = "git::https://github.com/raringgroup/terraform-aws-security-group.git?ref=v0.1.0"
  context  = module.context.self

  attributes                    = [each.key]
  allow_all_egress              = true
  create_before_destroy         = true
  inline_rules_enabled          = false
  revoke_rules_on_delete        = false
  rule_matrix                   = []
  rules                         = []
  security_group_create_timeout = "10m"
  security_group_delete_timeout = "15m"
  security_group_description    = "API Gateway VPC Link: ${each.key}"
  security_group_name           = []
  target_security_group_id      = []
  vpc_id                        = each.value.vpc_id

  rules_map = {
    ingress-https-from-internet = [{
      description = "Allow ingress from internet"
      cidr_blocks = ["0.0.0.0/0"]
      type        = "ingress"
      protocol    = "tcp"
      from_port   = var.dns_name != "" ? 443 : 80
      to_port     = var.dns_name != "" ? 443 : 80
    }]
  }
}
