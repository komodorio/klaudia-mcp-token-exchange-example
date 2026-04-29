# Komodor Klaudia MCP integration — token-exchange auth (Terraform example)

A ready-to-clone Terraform project that provisions a [Komodor Klaudia](https://komodor.com/) skill plus an MCP integration authenticated via [RFC 8693 token exchange](https://datatracker.ietf.org/doc/html/rfc8693).

The example uses **agent-tunnel connectivity**: the Komodor agent in your cluster reads a token from a file path on the agent pod, exchanges it at your STS / OIDC token-exchange endpoint, and forwards the resulting access token to your internal MCP server. The default file path is the Kubernetes projected service-account token, but any JWT readable by the agent pod works.

```mermaid
sequenceDiagram
  participant Klaudia as Klaudia (Komodor control plane)
  participant Agent as Komodor Agent (in your cluster)
  participant STS as Token-exchange endpoint
  participant MCP as MCP server

  Klaudia->>Agent: Fetch subject token (JWT from file)
  Agent->>STS: POST token_url with subject_token
  STS-->>Agent: access_token + token_type
  Agent-->>Klaudia: access_token + token_type
  Klaudia->>Agent: Tool call via agent tunnel
  Agent->>MCP: "Authorization: {token_type} {access_token}"
  MCP-->>Agent: Tool result
  Agent-->>Klaudia: Response
```

## Prerequisites

- A Komodor account and an API key — generate one in the [API Keys settings page](https://app.komodor.com/settings/api-keys).
- A Kubernetes cluster connected to Komodor (the [Komodor agent](https://docs.komodor.com/Learn/Connect-your-Kubernetes-cluster.html) must be running). This is your `provider_cluster`.
- An MCP server reachable from inside that cluster (typically a `Service` in the same cluster).
- A token-exchange endpoint that accepts the JWT from `subject_token_path` as the `subject_token` and returns an access token the MCP server trusts.
- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.3`.
- The Komodor Terraform provider `>= 3.1.0` — see the [Terraform Registry page](https://registry.terraform.io/providers/komodorio/komodor/latest).

## Quickstart

```bash
git clone https://github.com/komodorio/klaudia-mcp-token-exchange-example.git
cd klaudia-mcp-token-exchange-example

cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars   # fill in the values for your environment

terraform init
terraform plan
terraform apply
```

After `apply`, the outputs include `skill_id` and `mcp_integration_id`. Open the [Komodor app](https://app.komodor.com/) to verify the skill and integration are listed and enabled, then trigger a Klaudia investigation against a workload in `provider_cluster` to see the MCP tools in action.

## What gets created

Two resources, in this order:

1. `komodor_klaudia_skill.mcp` — the skill that tells Klaudia when and how to use the MCP tools.
2. `komodor_mcp_integration.token_exchange` — the integration that wires Klaudia to your MCP server, references the skill above, and configures token-exchange auth.

See [main.tf](main.tf) for the full configuration and [variables.tf](variables.tf) for every knob.

## Common variations

### EU region

Set the API URL to the EU endpoint, either as a variable or via env var:

```hcl
komodor_api_url = "https://api.eu.komodor.com"
```

```sh
export KOMODOR_API_URL="https://api.eu.komodor.com"
```

### Direct subject token instead of a service-account file

If the agent doesn't run a workload with a projected SA token (or you want to inject the token via a Terraform variable), swap the `subject_token` block in [main.tf](main.tf):

```hcl
subject_token {
  value = var.subject_token_value   # mark sensitive in variables.tf
  type  = "urn:ietf:params:oauth:token-type:jwt"
}
```

### Public connectivity (no agent tunnel)

If your token-exchange endpoint and MCP server are reachable from the public internet and you do not need the agent in the path, change the `connectivity` block:

```hcl
connectivity {
  mode = "public"
}
```

Note that with `public` mode you cannot use `subject_token.file_path` (that file lives on the agent pod).

### Token rotation

The agent re-runs the token exchange whenever the previous access token expires (`expires_in_field` in the `response` block). If you are using the Kubernetes projected service-account token, kubelet rotates it automatically. For any other token file, ensure the file on disk is kept up to date by whatever system mounts it — Klaudia will always read the latest content before the next exchange.

## Reference

- Provider: [komodorio/komodor on the Terraform Registry](https://registry.terraform.io/providers/komodorio/komodor/latest)
- Resource docs: [komodor_mcp_integration](https://registry.terraform.io/providers/komodorio/komodor/latest/docs/resources/mcp_integration), [komodor_klaudia_skill](https://registry.terraform.io/providers/komodorio/komodor/latest/docs/resources/klaudia_skill)
- RFC 8693 — [OAuth 2.0 Token Exchange](https://datatracker.ietf.org/doc/html/rfc8693)
