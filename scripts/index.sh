#!/bin/bash
# Build full-text index of OpenClaw documentation
# Supports qmd for semantic search, falls back to grep

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INDEX_DIR="${HOME}/.openclaw/cache/openclaw-docs/index"
DOCS_DIR="${INDEX_DIR}/docs"
CACHE_DIR="${HOME}/.openclaw/cache/openclaw-docs"

mkdir -p "$DOCS_DIR"

# Fetch all docs
fetch_all() {
    echo "📥 Fetching all documentation..."
    
    local urls
    if [ -f "$SCRIPT_DIR/cache.sh" ]; then
        urls=$("$SCRIPT_DIR/cache.sh" urls 2>/dev/null)
    else
        urls=$(curl -s "https://docs.openclaw.ai/sitemap.xml" | sed -n 's/.*<loc>\([^<]*\)<\/loc>.*/\1/p' | sort)
    fi
    
    local total=$(echo "$urls" | wc -l | tr -d ' ')
    local count=0
    
    echo "$urls" | while read -r url; do
        count=$((count + 1))
        local path="${url#https://docs.openclaw.ai/}"
        local filename="${path//\//_}.md"
        
        # Skip if recently fetched (24 hours)
        if [ -f "$DOCS_DIR/$filename" ]; then
            local age
            if [[ "$OSTYPE" == "darwin"* ]]; then
                age=$(( $(date +%s) - $(stat -f %m "$DOCS_DIR/$filename") ))
            else
                age=$(( $(date +%s) - $(stat -c %Y "$DOCS_DIR/$filename") ))
            fi
            if [ "$age" -lt 86400 ]; then
                continue
            fi
        fi
        
        printf "\r[%d/%d] Fetching: %s" "$count" "$total" "$path"
        
        # Fetch content and extract text
        content=$(curl -s "$url" 2>/dev/null | \
            sed -n '/<article/,<\/article>/p' 2>/dev/null | \
            sed 's/<[^\u003e]*>//g' 2>/dev/null | \
            sed 's/&nbsp;/ /g; s/&amp;/\u0026/g; s/&lt;/</g; s/&gt;/>/g; s/&quot;/"/g' 2>/dev/null | \
            sed '/^[[:space:]]*$/d' 2>/dev/null | \
            head -1000)
        
        if [ -n "$content" ]; then
            echo "# $path" > "$DOCS_DIR/$filename"
            echo "# Source: $url" >> "$DOCS_DIR/$filename"
            echo "" >> "$DOCS_DIR/$filename"
            echo "$content" >> "$DOCS_DIR/$filename"
        fi
        
        # Rate limit
        sleep 0.3
    done
    
    echo ""
    echo "✅ Fetched docs to: $DOCS_DIR"
    echo "📊 Total files: $(ls -1 "$DOCS_DIR" 2>/dev/null | wc -l | tr -d ' ')"
}

# Search with qmd if available, otherwise grep
search() {
    local query="$1"
    
    if [ -z "$query" ]; then
        echo "Usage: index.sh search <query>"
        exit 1
    fi
    
    echo "🔍 Searching for: '$query'"
    echo ""
    
    if command -v qmd > /dev/null 2>&1; then
        echo "Using qmd for semantic search..."
        cd "$DOCS_DIR" 2>/dev/null && qmd query "$query"
    else
        echo "Using grep (qmd not installed)..."
        echo ""
        
        local results=$(grep -ril "$query" "$DOCS_DIR" 2>/dev/null | head -15)
        
        if [ -n "$results" ]; then
            echo "$results" | while read -r file; do
                local doc_name=$(basename "$file" .md | tr '_' '/')
                echo "📄 $doc_name"
                
                # Show matching lines
                grep -i "$query" "$file" 2>/dev/null | head -2 | sed 's/^/   /'
                echo ""
            done
        else
            echo "❌ No results found"
        fi
        
        echo "💡 Install qmd for better semantic search:"
        echo "   cargo install qmd"
    fi
}

# Quick grep search (without full index)
quick_search() {
    local query="$1"
    
    if [ -z "$query" ]; then
        echo "Usage: index.sh quick <query>"
        exit 1
    fi
    
    echo "🔍 Quick search (cached docs only): '$query'"
    echo ""
    
    if [ -d "$DOCS_DIR" ] && [ "$(ls -A "$DOCS_DIR" 2>/dev/null)" ]; then
        search "$query"
    else
        echo "⚠️ No cached docs found. Run 'index.sh fetch' first."
    fi
}

# Show status
status() {
    echo "📊 Index Status:"
    echo "  Directory: $DOCS_DIR"
    
    if [ -d "$DOCS_DIR" ]; then
        local count=$(ls -1 "$DOCS_DIR" 2>/dev/null | wc -l | tr -d ' ')
        local size=$(du -sh "$DOCS_DIR" 2>/dev/null | cut -f1)
        echo "  Files: $count"
        echo "  Size: $size"
        
        # Check age of newest file
        local newest
        if [[ "$OSTYPE" == "darwin"* ]]; then
            newest=$(stat -f %m "$DOCS_DIR"/* 2>/dev/null | sort -rn | head -1)
        else
            newest=$(stat -c %Y "$DOCS_DIR"/* 2>/dev/null | sort -rn | head -1)
        fi
        
        if [ -n "$newest" ]; then
            local age_hours=$(( ($(date +%s) - newest) / 3600 ))
            echo "  Last update: ${age_hours}h ago"
        fi
    else
        echo "  Status: Not initialized"
    fi
    
    # Check qmd availability
    if command -v qmd > /dev/null 2>&1; then
        echo "  qmd: ✅ Available"
    else
        echo "  qmd: ⚠️ Not installed (grep fallback available)"
    fi
}

# Update index (fetch + stats)
update() {
    echo "🔄 Updating documentation index..."
    fetch_all
    echo ""
    status
}

# CLI
case "${1:-}" in
    fetch) fetch_all ;;
    search) search "$2" ;;
    quick) quick_search "$2" ;;
    status) status ;;
    update) update ;;
    *)
        echo "📚 OpenClaw Docs Full-Text Index"
        echo ""
        echo "Usage: index.sh <command>"
        echo ""
        echo "Commands:"
        echo "  fetch          Download all docs"
        echo "  search <query>  Search with qmd/grep"
        echo "  quick <query>   Quick search (cached only)"
        echo "  status         Show index status"
        echo "  update         Fetch + status"
        ;;
esac
