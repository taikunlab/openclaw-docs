#!/bin/bash
# Advanced cache system for OpenClaw docs with TTL

CACHE_DIR="${HOME}/.openclaw/cache/openclaw-docs"
SITEMAP_CACHE="${CACHE_DIR}/sitemap.xml"
SNAPSHOT_DIR="${CACHE_DIR}/snapshots"
SITEMAP_URL="https://docs.openclaw.ai/sitemap.xml"
TTL_SECONDS=3600  # 1 hour

mkdir -p "$CACHE_DIR" "$SNAPSHOT_DIR"

# Check if cache exists and is fresh
is_cache_fresh() {
    if [ ! -f "$SITEMAP_CACHE" ]; then
        return 1
    fi
    
    local cache_age
    if [[ "$OSTYPE" == "darwin"* ]]; then
        cache_age=$(( $(date +%s) - $(stat -f %m "$SITEMAP_CACHE") ))
    else
        cache_age=$(( $(date +%s) - $(stat -c %Y "$SITEMAP_CACHE") ))
    fi
    
    [ "$cache_age" -lt "$TTL_SECONDS" ]
}

# Get sitemap (from cache or fresh)
get_sitemap() {
    if is_cache_fresh; then
        cat "$SITEMAP_CACHE"
    else
        echo "📥 Fetching fresh sitemap..." >&2
        curl -s "$SITEMAP_URL" | tee "$SITEMAP_CACHE"
    fi
}

# Extract URLs from sitemap
get_urls() {
    get_sitemap | sed -n 's/.*<loc>\([^<]*\)<\/loc>.*/\1/p' | sort
}

# Extract URLs with lastmod dates
get_urls_with_dates() {
    get_sitemap | awk '
        /<url>/ { url=""; lastmod="" }
        /<loc>/ { gsub(/.*<loc>|<\/loc>.*/, ""); url=$0 }
        /<lastmod>/ { gsub(/.*<lastmod>|<\/lastmod>.*/, ""); lastmod=$0 }
        /<\/url>/ { if(url) print lastmod "\t" url }
    ' | sort -r
}

# Force refresh
refresh() {
    rm -f "$SITEMAP_CACHE"
    get_sitemap > /dev/null
    echo "✅ Cache refreshed"
}

# Show cache status
status() {
    echo "📊 Cache Status:"
    echo "  Directory: $CACHE_DIR"
    echo "  Sitemap: $SITEMAP_CACHE"
    
    if [ -f "$SITEMAP_CACHE" ]; then
        local age
        if [[ "$OSTYPE" == "darwin"* ]]; then
            age=$(( $(date +%s) - $(stat -f %m "$SITEMAP_CACHE") ))
        else
            age=$(( $(date +%s) - $(stat -c %Y "$SITEMAP_CACHE") ))
        fi
        local mins=$((age / 60))
        echo "  Age: ${mins}m (TTL: $((TTL_SECONDS / 60))m)"
        echo "  URLs: $(get_urls | wc -l | tr -d ' ')"
        
        if [ "$age" -lt "$TTL_SECONDS" ]; then
            echo "  Status: 🟢 FRESH"
        else
            echo "  Status: 🟡 STALE (will refresh on next use)"
        fi
    else
        echo "  Status: 🔴 NOT INITIALIZED"
    fi
    
    # Show snapshots
    local snapshot_count=$(ls -1 "$SNAPSHOT_DIR"/*.txt 2>/dev/null | wc -l)
    echo "  Snapshots: $snapshot_count"
}

# Create snapshot for version tracking
snapshot() {
    local today=$(date +%Y-%m-%d-%H%M)
    local snapshot_file="${SNAPSHOT_DIR}/${today}.txt"
    
    get_urls > "$snapshot_file"
    echo "📸 Snapshot created: $today"
    echo "   Docs: $(wc -l < "$snapshot_file" | tr -d ' ')"
}

# List all snapshots
list_snapshots() {
    echo "📁 Available snapshots:"
    ls -1 "$SNAPSHOT_DIR"/*.txt 2>/dev/null | while read -r file; do
        local name=$(basename "$file" .txt)
        local count=$(wc -l < "$file" | tr -d ' ')
        echo "  📸 $name ($count docs)"
    done
    
    if [ -z "$(ls -A "$SNAPSHOT_DIR"/*.txt 2>/dev/null)" ]; then
        echo "  (none - run 'cache.sh snapshot' to create one)"
    fi
}

# Compare two snapshots
diff_snapshots() {
    local snap1="${SNAPSHOT_DIR}/${1}.txt"
    local snap2="${SNAPSHOT_DIR}/${2}.txt"
    
    if [ ! -f "$snap1" ]; then
        echo "❌ Snapshot not found: $1"
        return 1
    fi
    if [ ! -f "$snap2" ]; then
        echo "❌ Snapshot not found: $2"
        return 1
    fi
    
    echo "📊 Comparing $1 vs $2:"
    echo ""
    
    # Added
    local added=$(comm -13 "$snap1" "$snap2")
    if [ -n "$added" ]; then
        echo "➕ Added:"
        echo "$added" | sed 's|https://docs.openclaw.ai/||; s/^/   /'
        echo ""
    fi
    
    # Removed
    local removed=$(comm -23 "$snap1" "$snap2")
    if [ -n "$removed" ]; then
        echo "➖ Removed:"
        echo "$removed" | sed 's|https://docs.openclaw.ai/||; s/^/   /'
        echo ""
    fi
    
    if [ -z "$added" ] && [ -z "$removed" ]; then
        echo "✅ No changes detected"
    fi
}

# Show recently updated docs
recent() {
    local days="${1:-7}"
    local cutoff_date
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        cutoff_date=$(date -v-${days}d +%Y-%m-%d 2>/dev/null)
    else
        cutoff_date=$(date -d "$days days ago" +%Y-%m-%d)
    fi
    
    echo "📅 Docs updated in last $days days (since $cutoff_date):"
    echo ""
    
    get_urls_with_dates | while IFS=$'\t' read -r lastmod url; do
        if [ -n "$lastmod" ]; then
            local doc_date="${lastmod:0:10}"
            if [[ "$doc_date" > "$cutoff_date" ]] || [[ "$doc_date" == "$cutoff_date" ]]; then
                local short_url="${url#https://docs.openclaw.ai/}"
                echo "  $doc_date  $short_url"
            fi
        fi
    done | head -30
}

# CLI
case "${1:-}" in
    urls) get_urls ;;
    urls-dated) get_urls_with_dates ;;
    refresh) refresh ;;
    status) status ;;
    snapshot) snapshot ;;
    snapshots) list_snapshots ;;
    diff) diff_snapshots "$2" "$3" ;;
    recent) recent "$2" ;;
    raw) get_sitemap ;;
    *) 
        echo "📚 OpenClaw Docs Cache Manager"
        echo ""
        echo "Usage: cache.sh <command>"
        echo ""
        echo "Cache Commands:"
        echo "  urls              List all doc URLs"
        echo "  urls-dated        List URLs with lastmod dates"
        echo "  refresh           Force cache refresh"
        echo "  status            Show cache status"
        echo "  raw               Show raw sitemap"
        echo ""
        echo "Version Tracking:"
        echo "  snapshot          Create snapshot"
        echo "  snapshots         List all snapshots"
        echo "  diff <s1> <s2>    Compare two snapshots"
        echo "  recent [days]     Show recently updated (default: 7)"
        ;;
esac
