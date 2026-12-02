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
##  examples/complete/main.tf
##
##  An HTTP API with a proxy integration, a JWT authorizer, routes, throttling and access logs. Custom domain is off.
## ----------------------------------------------------------------------------

module "http_api" {
  source  = "../.."
  context = module.context.self

  description                  = "Example HTTP API"
  protocol_type                = "HTTP"
  api_version                  = "1.0.0"
  disable_execute_api_endpoint = false
  fail_on_warnings             = false
  route_selection_expression   = "$request.method $request.path"
  api_key_selection_expression = null

  cors_configuration = {
    allow_methods = ["GET", "POST"]
    allow_origins = ["https://raringgroup.com"]
    allow_headers = ["authorization", "content-type"]
    max_age       = 300
  }

  stage_name         = "$default"
  enable_auto_deploy = true
  stage_variables    = {}
  default_route_settings = {
    throttling_burst_limit = 100
    throttling_rate_limit  = 50
  }
  route_settings = {
    "GET /status" = {
      throttling_burst_limit = 10
      throttling_rate_limit  = 5
    }
  }
  access_logging_enabled            = true
  access_log_format                 = "$context.identity.sourceIp - - [$context.requestTime] \"$context.httpMethod $context.routeKey $context.protocol\" $context.status $context.responseLength $context.requestId $context.integrationErrorMessage"
  cloudwatch_logs_retention_in_days = 7

  authorizers = {
    jwt = {
      type             = "JWT"
      identity_sources = ["$request.header.Authorization"]
      jwt_configuration = {
        audience = ["example-audience"]
        issuer   = "https://example.auth0.com/"
      }
    }
  }

  integrations = {
    backend = {
      type                   = "HTTP_PROXY"
      method                 = "ANY"
      uri                    = "https://example.com/{proxy}"
      payload_format_version = "1.0"
      timeout_milliseconds   = 10000
    }
  }

  routes = {
    "GET /status" = {
      integration_key = "backend"
    }
    "ANY /{proxy+}" = {
      integration_key = "backend"
      authorizer_key  = "jwt"
    }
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
