#!/bin/sh
set -eu

version=0.1.0
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) platform=macos-aarch64; digest=ee30d5a20943b410896d1c700a7681ba75d8ec871f70c6dc077263774d659ec9 ;;
    Darwin-x86_64) platform=macos-x86_64; digest=68d2ab5d2cd8568c5645aa3db78721e5e22b455477a412d07519b04f79f0440c ;;
    Linux-aarch64) platform=linux-aarch64; digest=a841e02b02f684983c15d8d9c849537b3872cb69f5c13407c62bcbb5f73912c5 ;;
    Linux-x86_64) platform=linux-x86_64; digest=e1b40ea26bccd175653e29789ddcf03f3786f98a8cb9ef0085534595ed8eb3fc ;;
    *) echo "Unsupported platform for AI Instruction Checker" >&2; exit 2 ;;
esac

asset=ai-instruction-checker-$version-$platform
binary=vendor/bin/$asset
if [ ! -f "$binary" ]; then
    mkdir -p vendor/bin
    tmp=$(mktemp "$binary.XXXXXX")
    trap 'rm -f "$tmp"' EXIT
    curl -fsSL "https://github.com/agentic-vibes/ai-instruction-checker/releases/download/$version/$asset" -o "$tmp"
    echo "$digest  $tmp" | shasum -a 256 -c -
    chmod +x "$tmp"
    mv "$tmp" "$binary"
else
    echo "$digest  $binary" | shasum -a 256 -c -
fi

"$binary" check . --config instruction-checker.toml --cwd skills/github-readme-generator --profile all --fail-on warning "$@"
