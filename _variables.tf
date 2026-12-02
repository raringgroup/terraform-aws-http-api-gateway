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
##  _variables.tf
##
##  Input variables.
## ----------------------------------------------------------------------------

## API
variable "description" {
  type        = string
  description = "Description of the API, also used for the stage and deployment"
}

variable "protocol_type" {
  type        = string
  description = "API protocol: HTTP or WEBSOCKET"

  validation {
    condition     = contains(["HTTP", "WEBSOCKET"], var.protocol_type)
    error_message = "protocol_type must be HTTP or WEBSOCKET."
  }
}

variable "api_version" {
  type        = string
  description = "Version identifier of the API"
}

variable "disable_execute_api_endpoint" {
  type        = bool
  description = "Disable the default execute-api endpoint so the API is reachable only through the custom domain"
}

variable "fail_on_warnings" {
  type        = bool
  description = "Fail the API import when a warning is raised"
}

variable "route_selection_expression" {
  type        = string
  description = "Route selection expression, for example '$request.method $request.path' (HTTP) or '$request.body.action' (WEBSOCKET)"
}

variable "api_key_selection_expression" {
  type        = string
  description = "WEBSOCKET only. Expression used to select the API key from the request, for example '$request.header.x-api-key'. Use null for HTTP APIs"
}

variable "cors_configuration" {
  type = object({
    allow_credentials = optional(bool)
    allow_headers     = optional(list(string))
    allow_methods     = optional(list(string))
    allow_origins     = optional(list(string))
    expose_headers    = optional(list(string))
    max_age           = optional(number)
  })
  description = "CORS configuration for HTTP APIs. Use null to disable"
}


## Stage
variable "stage_name" {
  type        = string
  description = "Name of the stage, for example '$default'"
}

variable "enable_auto_deploy" {
  type        = bool
  description = "Deploy automatically on every change to the API. When false the module creates an aws_apigatewayv2_deployment and attaches it to the stage"
}

variable "stage_variables" {
  type        = map(string)
  description = "Stage variables"
}

variable "default_route_settings" {
  type = object({
    data_trace_enabled       = optional(bool)
    detailed_metrics_enabled = optional(bool)
    logging_level            = optional(string)
    throttling_burst_limit   = optional(number)
    throttling_rate_limit    = optional(number)
  })
  description = "Default settings for every route of the stage. Use null to leave the AWS defaults"
}

variable "route_settings" {
  type = map(object({
    data_trace_enabled       = optional(bool)
    detailed_metrics_enabled = optional(bool)
    logging_level            = optional(string)
    throttling_burst_limit   = optional(number)
    throttling_rate_limit    = optional(number)
  }))
  description = "Per-route settings for the stage, keyed by route key, for example 'GET /pets'"
}

variable "access_logging_enabled" {
  type        = bool
  description = "Create a CloudWatch log group and write stage access logs to it"
}

variable "access_log_format" {
  type        = string
  description = "Format of the CloudWatch access logs"
}

variable "cloudwatch_logs_retention_in_days" {
  type        = number
  description = "Days to retain access logs. Valid values: 0 (never expire), 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653"
}


## Authorizers
variable "authorizers" {
  type = map(object({
    type                    = string
    credentials_arn         = optional(string)
    payload_format_version  = optional(string)
    result_ttl_in_seconds   = optional(number)
    uri                     = optional(string)
    enable_simple_responses = optional(bool)
    identity_sources        = optional(list(string))
    jwt_configuration = optional(object({
      audience = list(string)
      issuer   = string
    }))
  }))
  description = "Authorizers keyed by name. type is JWT or REQUEST. JWT uses jwt_configuration; REQUEST uses uri (the Lambda invoke ARN)"
}


## Integrations
variable "integrations" {
  type = map(object({
    type                          = string
    method                        = optional(string)
    uri                           = optional(string)
    subtype                       = optional(string)
    description                   = optional(string)
    credentials_arn               = optional(string)
    vpc_link_key                  = optional(string)
    content_handling_strategy     = optional(string)
    passthrough_behavior          = optional(string)
    payload_format_version        = optional(string)
    request_parameters            = optional(map(string))
    request_templates             = optional(map(string))
    template_selection_expression = optional(string)
    timeout_milliseconds          = optional(number)
    response_parameters = optional(list(object({
      status_code = string
      mappings    = map(string)
    })))
    tls_config = optional(object({
      server_name_to_verify = string
    }))
  }))
  description = "Integrations keyed by name. type is AWS, AWS_PROXY, HTTP, HTTP_PROXY or MOCK. vpc_link_key names an entry of vpc_links (private integration)"
}

variable "integration_responses" {
  type = map(object({
    integration_key               = string
    integration_response_key      = string
    content_handling_strategy     = optional(string)
    response_templates            = optional(map(string))
    template_selection_expression = optional(string)
  }))
  description = "WEBSOCKET integration responses keyed by name. integration_key names an entry of integrations"
}

variable "vpc_links" {
  type = map(object({
    vpc_id     = string
    subnet_ids = list(string)
  }))
  description = "VPC links keyed by name. Each creates a security group for the link"
}


## Models and Routes
variable "models" {
  type = map(object({
    content_type = string
    schema       = string
    description  = optional(string)
  }))
  description = "JSON-schema models keyed by model name"
}

variable "routes" {
  type = map(object({
    integration_key                     = string
    authorizer_key                      = optional(string)
    api_key_required                    = optional(bool)
    authorization_scopes                = optional(list(string))
    model_selection_expression          = optional(string)
    operation_name                      = optional(string)
    request_models                      = optional(map(string))
    request_parameters                  = optional(map(bool))
    route_response_selection_expression = optional(string)
  }))
  description = "Routes keyed by route key, for example 'GET /pets', 'ANY /{proxy+}', '$default' or '$connect'. integration_key and authorizer_key name entries of integrations and authorizers. request_parameters maps a parameter key to whether it is required"
}

variable "route_responses" {
  type = map(object({
    route_key                  = string
    route_response_key         = string
    model_selection_expression = optional(string)
    response_models            = optional(map(string))
  }))
  description = "WEBSOCKET route responses keyed by name. route_key names an entry of routes"
}


## Custom Domain
variable "dns_name" {
  type        = string
  description = "Custom domain name. Empty string disables the custom domain, mapping, routing rules and DNS records"
}

variable "acm_certificate_arn" {
  type        = string
  description = "ACM certificate ARN for the custom domain. Required when dns_name is set"
}

variable "domain_routing_mode" {
  type        = string
  description = "How the custom domain routes requests: API_MAPPING_ONLY, ROUTING_RULE_ONLY or ROUTING_RULE_THEN_API_MAPPING"

  validation {
    condition     = contains(["API_MAPPING_ONLY", "ROUTING_RULE_ONLY", "ROUTING_RULE_THEN_API_MAPPING"], var.domain_routing_mode)
    error_message = "domain_routing_mode must be API_MAPPING_ONLY, ROUTING_RULE_ONLY or ROUTING_RULE_THEN_API_MAPPING."
  }
}

variable "api_mapping_key" {
  type        = string
  description = "Base path of the API mapping, for example 'v1'. Use null to map the root"
}

variable "routing_rules" {
  type = map(object({
    priority = number
    actions = list(object({
      api_id          = string
      stage           = string
      strip_base_path = optional(bool)
    }))
    conditions = list(object({
      match_base_paths = optional(list(string))
      match_headers = optional(object({
        header     = string
        value_glob = string
      }))
    }))
  }))
  description = "Routing rules for the custom domain, keyed by name. Rules can only target REST API stages, so api_id is a REST API id, not this module's API. Needs domain_routing_mode other than API_MAPPING_ONLY"
}

variable "route53_zone_ids" {
  type        = list(string)
  description = "Route 53 hosted zone ids that get an alias record for the custom domain"
}

variable "route53_zone_ids_count" {
  type        = number
  description = "Number of entries in route53_zone_ids (must be known at plan time)"
}
