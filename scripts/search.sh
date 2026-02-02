#!/bin/bash
# OpenClaw Docs Search Script

DOCS_DIR="$(dirname "$0")/../docs"
SNIPPETS_DIR="$(dirname "$0")/../snippets"

keyword="$1"

if [ -z "$keyword" ]; then
    echo "Usage: $0 <keyword>"
    echo "Example: $0 telegram"
    exit 1
fi

echo "🔍 Searching OpenClaw docs for: '$keyword'"
echo ""

# Search in docs
if [ -d "$DOCS_DIR" ]; then
    results=$(grep -r -i "$keyword" "$DOCS_DIR" 2>/dev/null | head -20)
    if [ -n "$results" ]; then
        echo "📚 Documentation matches:"
        echo "$results" | while read -r line; do
            file=$(echo "$line" | cut -d: -f1)
            content=$(echo "$line" | cut -d: -f2-)
            echo "  📄 $(basename "$file"): $content"
        done
        echo ""
    fi
fi

# Search in snippets
if [ -d "$SNIPPETS_DIR" ]; then
    snippet_results=$(grep -r -i "$keyword" "$SNIPPETS_DIR" 2>/dev/null | head -10)
    if [ -n "$snippet_results" ]; then
        echo "🧩 Snippet matches:"
        echo "$snippet_results" | while read -r line; do
            file=$(echo "$line" | cut -d: -f1)
            echo "  📄 $(basename "$file")"
        done
        echo ""
    fi
fi

# Show available resources if no results
if [ -z "$results" ] && [ -z "$snippet_results" ]; then
    echo "❌ No results found for '$keyword'"
    echo ""
    echo "📁 Available documentation:"
    ls -1 "$DOCS_DIR" 2>/dev/null | sed 's/^/  📄 /'
    echo ""
    echo "🧩 Available snippets:"
    ls -1 "$SNIPPETS_DIR" 2>/dev/null | sed 's/^/  📄 /'
fi
