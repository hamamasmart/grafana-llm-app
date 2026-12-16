# hamamasmart fork of the Grafana LLM app

**Branches:**
- `main` mirrors upstream.
- `hamama/v<version>` branches are an upstream release tag plus one fix: Grafana MCP tools only do what the signed-in user's own Grafana permissions allow. Upstream PR: https://github.com/grafana/grafana-llm-app/pull/1103

**Releases:**
- Pushing a tag `v<upstream version>-hamama.<n>` on such a branch runs `.github/workflows/hamama-release.yml`.
- That workflow publishes a plugin zip to GitHub Releases: the official upstream release, with every backend rebuilt from the branch (`hamama/build-release.sh`).
- Upstream's own workflows (publishing to grafana.com and npm, signing) are removed on these branches.

When upstream releases the fix, use the official plugin and archive this fork.

Not affiliated with or endorsed by Grafana Labs.
