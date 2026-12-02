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
##  examples/complete/_outputs.tf
##
##  Output values.
## ----------------------------------------------------------------------------

output "api_endpoint" {
  description = "Default endpoint of the API."
  value       = module.http_api.api_endpoint
}

output "stage_invoke_url" {
  description = "URL that invokes the stage."
  value       = module.http_api.stage_invoke_url
}

output "route_ids" {
  description = "Route identifiers."
  value       = module.http_api.route_ids
}
