The official Grafana LLM app release with its backend rebuilt from this branch. The branch adds one fix: **Grafana MCP tools only do what the signed-in user's own Grafana permissions allow.**

**Why:** outside Grafana Cloud, MCP tools call Grafana with the plugin's managed service account. Without the fix, any signed-in user (even a Viewer) gets that account's permissions through the MCP endpoint. Upstream PR: https://github.com/grafana/grafana-llm-app/pull/1103

**Install (Grafana 12+)**

```
GF_PLUGINS_PREINSTALL_SYNC=grafana-llm-app@<version>@<zip URL from this release>
GF_PLUGINS_ALLOW_LOADING_UNSIGNED_PLUGINS=grafana-llm-app
```

**Setup**
- Unsigned, because rebuilding the backend invalidates Grafana Labs' signature.
- The MCP tools need a managed service account: set `GF_AUTH_MANAGED_SERVICE_ACCOUNTS_ENABLED=true` and `GF_FEATURE_TOGGLES_ENABLE=externalServiceAccounts`.
- To limit tools to each user's permissions, set `jsonData.mcp.enforceUserPermissions: true` in the plugin settings.

**Contents**
- The frontend and assets are the official release's, unchanged.
- Backends for linux (amd64, arm64, arm), darwin (amd64, arm64) and windows (amd64).
- `.sha256` holds the zip's checksum.

Not affiliated with or endorsed by Grafana Labs.
