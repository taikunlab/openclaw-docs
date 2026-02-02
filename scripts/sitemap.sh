#!/bin/bash
# Fetch and display OpenClaw documentation sitemap organized by category

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SITEMAP_URL="https://docs.openclaw.ai/sitemap.xml"

echo "📚 OpenClaw Documentation Structure"
echo "===================================="
echo ""

# Get URLs (use cache if available)
if [ -f "$SCRIPT_DIR/cache.sh" ]; then
    URLS=$("$SCRIPT_DIR/cache.sh" urls 2>/dev/null)
else
    URLS=$(curl -s "$SITEMAP_URL" | sed -n 's/.*<loc>\([^<]*\)<\/loc>.*/\1/p' | sort)
fi

# Function to print category
print_category() {
    local category="$1"
    local emoji="$2"
    local pattern="$3"
    
    local matches=$(echo "$URLS" | grep -E "$pattern" | sed 's|https://docs.openclaw.ai/||')
    if [ -n "$matches" ]; then
        echo "$emoji $category"
        echo "$matches" | sed 's/^/  - /'
        echo ""
    fi
}

# Print each category
print_category "Getting Started" "🚀" "/start/"
print_category "Gateway & Operations" "🔧" "/gateway/"
print_category "Channels (Discord, Telegram, etc.)" "💬" "/channels/"
print_category "Core Concepts" "🧠" "/concepts/"
print_category "Tools" "🛠️" "/tools/"
print_category "Automation (Cron, Webhooks)" "⚡" "/automation/"
print_category "CLI Commands" "💻" "/cli/"
print_category "Platforms (macOS, Linux, iOS)" "📱" "/platforms/"
print_category "Nodes (Camera, Audio)" "📡" "/nodes/"
print_category "Web Interfaces" "🌐" "/web/"
print_category "Installation" "📦" "/install/"
print_category "Reference" "📚" "/reference/"

# Count total docs
TOTAL=$(echo "$URLS" | wc -l | tr -d ' ')
echo "📊 Total documentation pages: $TOTAL"
echo ""
echo "💡 Use './scripts/fetch-doc.sh <path>' to download specific docs"
echo "💡 Use './scripts/cache.sh recent' to see recent updates"
