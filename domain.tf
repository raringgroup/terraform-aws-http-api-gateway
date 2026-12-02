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
##  domain.tf
##
##  Custom domain name, API mapping, routing rules and Route 53 records.
## ----------------------------------------------------------------------------

locals {
  domain_enabled = module.context.enabled && var.dns_name != ""
}

## Domain Name
resource "aws_apigatewayv2_domain_name" "this" {
  count = local.domain_enabled ? 1 : 0

  domain_name  = var.dns_name
  routing_mode = var.domain_routing_mode
  tags         = module.context.tags

  domain_name_configuration {
    certificate_arn = var.acm_certificate_arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }

  timeouts {
    create = "10m"
    update = "10m"
  }
}


## API Mapping
## Not used when the domain routes only through routing rules.
resource "aws_apigatewayv2_api_mapping" "this" {
  count = local.domain_enabled && var.domain_routing_mode != "ROUTING_RULE_ONLY" ? 1 : 0

  api_id          = local.api_id
  api_mapping_key = var.api_mapping_key
  domain_name     = one(aws_apigatewayv2_domain_name.this[*].domain_name)
  stage           = one(aws_apigatewayv2_stage.this[*].id)
}


## Routing Rules
## A rule sends requests for the custom domain to a REST API stage, by base path or header.
resource "aws_apigatewayv2_routing_rule" "this" {
  for_each = module.context.enabled ? var.routing_rules : {}

  domain_name = one(aws_apigatewayv2_domain_name.this[*].domain_name)
  priority    = each.value.priority

  dynamic "action" {
    for_each = each.value.actions
    content {
      invoke_api {
        api_id          = action.value.api_id
        stage           = action.value.stage
        strip_base_path = action.value.strip_base_path
      }
    }
  }

  dynamic "condition" {
    for_each = each.value.conditions
    content {
      dynamic "match_base_paths" {
        for_each = condition.value.match_base_paths == null ? [] : [condition.value.match_base_paths]
        content {
          any_of = match_base_paths.value
        }
      }

      dynamic "match_headers" {
        for_each = condition.value.match_headers == null ? [] : [condition.value.match_headers]
        content {
          any_of {
            header     = match_headers.value.header
            value_glob = match_headers.value.value_glob
          }
        }
      }
    }
  }

  lifecycle {
    precondition {
      condition     = var.dns_name != ""
      error_message = "routing_rules need a custom domain: set dns_name."
    }
  }
}


## Route 53
resource "aws_route53_record" "this" {
  count = local.domain_enabled ? var.route53_zone_ids_count : 0

  name    = one(aws_apigatewayv2_domain_name.this[*].domain_name)
  type    = "A"
  zone_id = var.route53_zone_ids[count.index]

  alias {
    name                   = one(aws_apigatewayv2_domain_name.this[*].domain_name_configuration[0].target_domain_name)
    zone_id                = one(aws_apigatewayv2_domain_name.this[*].domain_name_configuration[0].hosted_zone_id)
    evaluate_target_health = false
  }
}
