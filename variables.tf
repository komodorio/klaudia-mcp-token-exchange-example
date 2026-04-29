variable "komodor_api_key" {
  type        = string
  sensitive   = true
  description = "Komodor API key. Generate one in https://app.komodor.com/settings/api-keys."
}

variable "komodor_api_url" {
  type        = string
  default     = "https://api.komodor.com"
  description = "Komodor API base URL. Use https://api.eu.komodor.com for the EU region."
}

variable "provider_cluster" {
  type        = string
  description = "Name of the Komodor-connected Kubernetes cluster whose agent will open the tunnel and perform the token exchange. The agent pod must be able to reach var.token_url and var.mcp_server_url."
}

variable "mcp_server_url" {
  type        = string
  description = "URL of the MCP server reachable from inside var.provider_cluster (e.g. http://internal-mcp.svc.cluster.local:8080/mcp)."
}

variable "mcp_transport" {
  type        = string
  default     = "streamable-http"
  description = "MCP transport protocol: sse or streamable-http."

  validation {
    condition     = contains(["sse", "streamable-http"], var.mcp_transport)
    error_message = "mcp_transport must be either \"sse\" or \"streamable-http\"."
  }
}

variable "token_url" {
  type        = string
  description = "RFC 8693 token-exchange endpoint that accepts the cluster's service-account JWT as subject_token."
}

variable "audience" {
  type        = string
  description = "Target audience for the exchanged access token (the MCP server's expected `aud` claim)."
}

variable "subject_token_path" {
  type        = string
  default     = "/var/run/secrets/kubernetes.io/serviceaccount/token"
  description = "Path on the agent pod to the JWT used as the subject_token. Defaults to the projected service-account token."
}

variable "skill_name" {
  type        = string
  default     = "mcp-token-exchange-skill"
  description = "Unique name for the Klaudia skill attached to the integration."
}

variable "skill_description" {
  type        = string
  default     = "Skill that lets Klaudia call an internal MCP server authenticated via RFC 8693 token exchange."
  description = "Short description shown in the Komodor UI."
}

variable "skill_instructions" {
  type        = string
  default     = <<-EOT
    Use the connected MCP server's tools to enrich investigations with internal
    knowledge. Prefer MCP results over generic guesses, and cite the tool name
    in your reasoning.
  EOT
  description = "Instructions injected into Klaudia's prompt when this skill is active."
}

variable "integration_name" {
  type        = string
  default     = "mcp-token-exchange"
  description = "Stable machine-safe name for the MCP integration."
}
