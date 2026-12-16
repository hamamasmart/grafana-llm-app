#!/usr/bin/env bash
# Build the hamamasmart release of the Grafana LLM app: the official upstream
# release (frontend, assets) with every backend binary rebuilt from this
# branch, which adds a fix limiting MCP tools to the signed-in user's own
# Grafana permissions (upstream PR: https://github.com/grafana/grafana-llm-app/pull/1103).
# Rebuilding the backend invalidates Grafana Labs' signature, so the result is
# unsigned: allow it with GF_PLUGINS_ALLOW_LOADING_UNSIGNED_PLUGINS=grafana-llm-app.
#
#   hamama/build-release.sh <release-tag> <out-dir>     e.g. v1.3.0-hamama.1 dist/
set -euo pipefail

tag="${1:?release tag, e.g. v1.3.0-hamama.1}"
out="${2:?output dir}"
upstream_version="${tag#v}"; upstream_version="${upstream_version%%-hamama.*}"
# Pinned checksums of the official release zips this branch is based on.
case "$upstream_version" in
  1.3.0) upstream_sha256=e2fe4cafd75ee2c9b6b5a949e66c87f6cbd8876dd1506b58f5705f7332f5e4b0 ;;
  *) echo "no pinned checksum for upstream $upstream_version" >&2; exit 1 ;;
esac

repo=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
curl -fsSL --retry 3 -o "$work/upstream.zip" \
  "https://grafana.com/api/plugins/grafana-llm-app/versions/${upstream_version}/download"
echo "${upstream_sha256}  $work/upstream.zip" | sha256sum -c --quiet -
unzip -q "$work/upstream.zip" -d "$work/pkg"
plugin="$work/pkg/grafana-llm-app"
rm -f "$plugin"/gpx_llm_* "$plugin/MANIFEST.txt"

version="${tag#v}"
build_info="{\"time\":$(date +%s)000,\"pluginID\":\"grafana-llm-app\",\"version\":\"${version}\"}"
for target in linux/amd64 linux/arm64 linux/arm darwin/amd64 darwin/arm64 windows/amd64; do
  os="${target%/*}"; arch="${target#*/}"; ext=""; [ "$os" = windows ] && ext=".exe"
  (cd "$repo/packages/grafana-llm-app" && CGO_ENABLED=0 GOOS="$os" GOARCH="$arch" go build -trimpath \
    -o "$plugin/gpx_llm_${os}_${arch}${ext}" \
    -ldflags "-w -s -X main.version=${version} -X 'github.com/grafana/grafana-plugin-sdk-go/build.buildInfoJSON=${build_info}'" \
    ./pkg)
done

mkdir -p "$out"; out_abs=$(cd "$out" && pwd)
zip_name="grafana-llm-app-${version}.zip"
(cd "$work/pkg" && zip -qr "$out_abs/$zip_name" grafana-llm-app)
(cd "$out_abs" && sha256sum "$zip_name" > "$zip_name.sha256")
cat "$out_abs/$zip_name.sha256"
