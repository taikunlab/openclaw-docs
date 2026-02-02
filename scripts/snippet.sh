#!/bin/bash
# Show configuration snippets

SNIPPETS_DIR="$(dirname "$0")/../snippets"

snippet_name="$1"

if [ -z "$snippet_name" ]; then
    echo "🧩 Available snippets:"
    ls -1 "$SNIPPETS_DIR"/*.md 2>/dev/null | xargs -n1 basename | sed 's/.md$//' | sed 's/^/  📄 /'
    echo ""
    echo "Usage: $0 <snippet-name>"
    echo "Example: $0 telegram-config"
    exit 0
fi

snippet_file="$SNIPPETS_DIR/$snippet_name.md"

if [ -f "$snippet_file" ]; then
    echo "🧩 Snippet: $snippet_name"
    echo ""
    cat "$snippet_file"
else
    echo "❌ Snippet not found: $snippet_name"
    echo ""
    echo "Available snippets:"
    ls -1 "$SNIPPETS_DIR"/*.md 2>/dev/null | xargs -n1 basename | sed 's/.md$//' | sed 's/^/  📄 /'
fi
