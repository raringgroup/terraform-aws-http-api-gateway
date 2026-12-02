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
##  authorizers.tf
##
##  JWT and Lambda (REQUEST) authorizers.
## ----------------------------------------------------------------------------

resource "aws_apigatewayv2_authorizer" "this" {
  for_each = module.context.enabled ? var.authorizers : {}

  api_id                            = local.api_id
  name                              = each.key
  authorizer_type                   = each.value.type
  authorizer_credentials_arn        = each.value.credentials_arn
  authorizer_payload_format_version = each.value.payload_format_version
  authorizer_result_ttl_in_seconds  = each.value.result_ttl_in_seconds
  authorizer_uri                    = each.value.uri
  enable_simple_responses           = each.value.enable_simple_responses
  identity_sources                  = each.value.identity_sources

  dynamic "jwt_configuration" {
    for_each = each.value.jwt_configuration == null ? [] : [each.value.jwt_configuration]
    content {
      audience = jwt_configuration.value.audience
      issuer   = jwt_configuration.value.issuer
    }
  }
}
