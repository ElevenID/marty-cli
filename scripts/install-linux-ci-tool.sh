#!/usr/bin/env bash
set -euo pipefail

[[ "$(uname -s):$(uname -m)" == Linux:x86_64 && $# -gt 0 ]]
: "${RUNNER_TEMP:?}" "${GITHUB_PATH:?}"
tools_dir="$RUNNER_TEMP/marty-ci-tools"
mkdir -p "$tools_dir"
scratch=$(mktemp -d "$RUNNER_TEMP/marty-tool-install.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT

for tool in "$@"; do
  case "$tool" in
    cargo-cyclonedx)
      member="cargo-cyclonedx-x86_64-unknown-linux-musl/cargo-cyclonedx"
      url="https://github.com/CycloneDX/cyclonedx-rust-cargo/releases/download/cargo-cyclonedx-0.5.9/cargo-cyclonedx-x86_64-unknown-linux-musl.tar.xz"
      digest=9bd3e599314f50810c9d98b8b68a617ff9d3cc20873968d90b29d121f6b226ff
      ;;
    wasm-bindgen)
      member="wasm-bindgen-0.2.127-x86_64-unknown-linux-musl/wasm-bindgen"
      url="https://github.com/wasm-bindgen/wasm-bindgen/releases/download/0.2.127/wasm-bindgen-0.2.127-x86_64-unknown-linux-musl.tar.gz"
      digest=61d4a7dc85acfa0d2354ccc0b8361928c7e52a746d17f28ebaa795ed3dc1614a
      ;;
    *) printf 'Unsupported CI tool: %s\n' "$tool" >&2; exit 2 ;;
  esac
  curl --fail --silent --show-error --location --proto '=https' \
    --retry 3 --max-time 60 --output "$scratch/archive" "$url"
  printf '%s  %s\n' "$digest" "$scratch/archive" | sha256sum --check --status
  tar --extract --to-stdout --file "$scratch/archive" -- "$member" > "$scratch/$tool"
  install -m 0755 "$scratch/$tool" "$tools_dir/$tool"
done

printf '%s\n' "$tools_dir" >> "$GITHUB_PATH"
