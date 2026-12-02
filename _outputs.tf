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
##  _outputs.tf
##
##  Output values.
## ----------------------------------------------------------------------------

output "id" {
  description = "The API identifier (empty when the module is disabled)"
  value       = try(aws_apigatewayv2_api.this[0].id, "")
}

output "arn" {
  description = "The ARN of the API (empty when the module is disabled)"
  value       = try(aws_apigatewayv2_api.this[0].arn, "")
}

output "api_endpoint" {
  description = "The default endpoint of the API (empty when the module is disabled)"
  value       = try(aws_apigatewayv2_api.this[0].api_endpoint, "")
}

output "execution_arn" {
  description = "The ARN prefix used in IAM policies and Lambda permissions for this API (empty when the module is disabled)"
  value       = try(aws_apigatewayv2_api.this[0].execution_arn, "")
}

output "stage_id" {
  description = "The identifier of the stage (empty when the module is disabled)"
  value       = try(aws_apigatewayv2_stage.this[0].id, "")
}

output "stage_arn" {
  description = "The ARN of the stage (empty when the module is disabled)"
  value       = try(aws_apigatewayv2_stage.this[0].arn, "")
}

output "stage_invoke_url" {
  description = "The URL that invokes the stage (empty when the module is disabled)"
  value       = try(aws_apigatewayv2_stage.this[0].invoke_url, "")
}

output "deployment_id" {
  description = "The identifier of the deployment (empty when auto deploy is on or the module is disabled)"
  value       = try(aws_apigatewayv2_deployment.this[0].id, "")
}

output "domain_name" {
  description = "The custom domain name (empty when dns_name is empty)"
  value       = try(aws_apigatewayv2_domain_name.this[0].domain_name, "")
}

output "regional_domain_name" {
  description = "The target domain name of the custom domain (empty when dns_name is empty)"
  value       = try(aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].target_domain_name, "")
}

output "regional_zone_id" {
  description = "The Route 53 hosted zone id of the custom domain (empty when dns_name is empty)"
  value       = try(aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].hosted_zone_id, "")
}

output "api_mapping_id" {
  description = "The identifier of the API mapping (empty when there is none)"
  value       = try(aws_apigatewayv2_api_mapping.this[0].id, "")
}

output "authorizer_ids" {
  description = "Authorizer identifiers, keyed like the authorizers input"
  value       = { for k, v in aws_apigatewayv2_authorizer.this : k => v.id }
}

output "integration_ids" {
  description = "Integration identifiers, keyed like the integrations input"
  value       = { for k, v in aws_apigatewayv2_integration.this : k => v.id }
}

output "integration_response_ids" {
  description = "Integration response identifiers, keyed like the integration_responses input"
  value       = { for k, v in aws_apigatewayv2_integration_response.this : k => v.id }
}

output "model_ids" {
  description = "Model identifiers, keyed like the models input"
  value       = { for k, v in aws_apigatewayv2_model.this : k => v.id }
}

output "route_ids" {
  description = "Route identifiers, keyed like the routes input"
  value       = { for k, v in aws_apigatewayv2_route.this : k => v.id }
}

output "route_response_ids" {
  description = "Route response identifiers, keyed like the route_responses input"
  value       = { for k, v in aws_apigatewayv2_route_response.this : k => v.id }
}

output "routing_rule_arns" {
  description = "Routing rule ARNs, keyed like the routing_rules input"
  value       = { for k, v in aws_apigatewayv2_routing_rule.this : k => v.routing_rule_arn }
}

output "vpc_link_ids" {
  description = "VPC link identifiers, keyed like the vpc_links input"
  value       = { for k, v in aws_apigatewayv2_vpc_link.this : k => v.id }
}
