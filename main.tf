resource "komodor_klaudia_skill" "mcp" {
  name         = var.skill_name
  description  = var.skill_description
  instructions = var.skill_instructions

  clusters   = ["*"]
  is_enabled = true
}

resource "komodor_mcp_integration" "token_exchange" {
  name     = var.integration_name
  skill_id = komodor_klaudia_skill.mcp.id

  connectivity {
    mode             = "agent-tunnel"
    provider_cluster = var.provider_cluster
  }

  mcp_server {
    url       = var.mcp_server_url
    transport = var.mcp_transport
  }

  auth {
    method = "token_exchange"

    token_exchange {
      token_url            = var.token_url
      grant_type           = "urn:ietf:params:oauth:grant-type:token-exchange"
      audience             = var.audience
      requested_token_type = "urn:ietf:params:oauth:token-type:access_token"

      subject_token {
        file_path = var.subject_token_path
        type      = "urn:ietf:params:oauth:token-type:jwt"
      }
    }

    upstream_header {
      name   = "Authorization"
      format = "{token_type} {access_token}"
    }

    response {
      token_field      = "access_token"
      token_type_field = "token_type"
      expires_in_field = "expires_in"
    }
  }
}
