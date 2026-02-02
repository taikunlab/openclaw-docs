#!/bin/bash
# Fetch OpenClaw documentation from official docs

DOCS_DIR="$(dirname "$0")/../docs"
BASE_URL="https://docs.openclaw.ai"

doc_path="$1"

if [ -z "$doc_path" ]; then
    echo "Usage: $0 <path>"
    echo "Example: $0 gateway/configuration"
    echo "         $0 concepts/session-tool"
    exit 1
fi

# Create docs dir if not exists
mkdir -p "$DOCS_DIR"

output_file="$DOCS_DIR/$(echo "$doc_path" | tr '/' '-').md"
url="$BASE_URL/$doc_path"

echo "📥 Fetching: $url"
echo "💾 Saving to: $output_file"

# Try to fetch with curl
if command -v curl > /dev/null 2>&1; then
    curl -s "$url" > "$output_file" 2>/dev/null
    if [ -s "$output_file" ]; then
        echo "✅ Downloaded successfully"
        echo "📊 Size: $(wc -c < "$output_file" | awk '{print $1}') bytes"
    else
        echo "⚠️ Downloaded empty file, saving reference link"
        echo "# $doc_path" > "$output_file"
        echo "URL: $url" >> "$output_file"
        echo "Status: Reference only - fetch manually" >> "$output_file"
    fi
else
    echo "⚠️ curl not available, creating reference"
    echo "# $doc_path" > "$output_file"
    echo "URL: $url" >> "$output_file"
    echo "Fetch manually or install curl" >> "$output_file"
fi
