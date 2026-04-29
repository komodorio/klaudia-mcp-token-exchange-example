output "skill_id" {
  description = "ID of the Klaudia skill attached to the MCP integration."
  value       = komodor_klaudia_skill.mcp.id
}

output "mcp_integration_id" {
  description = "ID of the Klaudia MCP integration."
  value       = komodor_mcp_integration.token_exchange.id
}
