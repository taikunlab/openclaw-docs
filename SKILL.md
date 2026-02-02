---
name: openclaw-docs
description: "Complete OpenClaw documentation expert with advanced cache, version tracking, full-text search, and auto-updates. Search, navigate, and configure OpenClaw with cached docs and ready-to-use snippets."
version: "1.1.0"
tags: [documentation, reference, configuration, troubleshooting, cache, indexing]
---

# OpenClaw Documentation Expert 📚 v1.1

Expert guide for OpenClaw configuration, troubleshooting, and best practices.
**With advanced caching, version tracking, and full-text search.**

## 🚀 Quick Start Commands

```bash
# Browse documentation structure
./scripts/sitemap.sh

# Search documentation
./scripts/search.sh telegram
./scripts/index.sh search "session tools"

# Get config snippet
./scripts/snippet.sh telegram-config

# Check for recent updates
./scripts/cache.sh recent 7

# Manage cache
./scripts/cache.sh status
./scripts/cache.sh refresh
```

---

## 🎯 Decision Tree

**"How do I set up X?"** → Check `snippets/` or `./scripts/snippet.sh <name>`
- Telegram → `snippet.sh telegram-config`
- Discord → `snippet.sh discord-config`
- WhatsApp → See docs or snippets

**"Why isn't X working?"** → Check troubleshooting
- General issues → `search.sh troubleshooting`
- Security → `snippet.sh security-hardening`
- Gateway → `fetch-doc.sh gateway/configuration`

**"How do I configure X?"** → Search or fetch
- Search: `./scripts/index.sh search "configuration"`
- Specific doc: `./scripts/fetch-doc.sh concepts/session-tool`

**"What's new in docs?"** → `./scripts/cache.sh recent 7`

---

## 📁 Available Scripts

### 🗺️ Navigation & Discovery
| Script | Purpose | Example |
|--------|---------|---------|
| `./scripts/sitemap.sh` | Show all docs by category | `sitemap.sh` |
| `./scripts/search.sh` | Quick search in local files | `search.sh telegram` |
| `./scripts/index.sh search` | Full-text search | `index.sh search "cron jobs"` |

### 💾 Cache & Version Tracking ⭐ NEW
| Script | Purpose | Example |
|--------|---------|---------|
| `./scripts/cache.sh status` | Check cache health | `cache.sh status` |
| `./scripts/cache.sh refresh` | Force refresh | `cache.sh refresh` |
| `./scripts/cache.sh recent` | Recent updates | `cache.sh recent 7` |
| `./scripts/cache.sh snapshot` | Create version snapshot | `cache.sh snapshot` |
| `./scripts/cache.sh diff` | Compare versions | `cache.sh diff 2026-02-01 2026-02-08` |

### 📥 Content Management
| Script | Purpose | Example |
|--------|---------|---------|
| `./scripts/fetch-doc.sh` | Download specific doc | `fetch-doc.sh gateway/configuration` |
| `./scripts/index.sh fetch` | Download all docs | `index.sh fetch` |
| `./scripts/index.sh update` | Update everything | `index.sh update` |

### 🧩 Snippets
| Script | Purpose | Example |
|--------|---------|---------|
| `./scripts/snippet.sh` | Show config snippet | `snippet.sh telegram-config` |

---

## 💾 Advanced Cache System

The skill includes a **smart caching system** with:
- **TTL (Time To Live)**: 1 hour for sitemap
- **Automatic refresh**: When stale, fetches fresh data
- **Version snapshots**: Track documentation changes over time
- **Disk-based storage**: `~/.openclaw/cache/openclaw-docs/`

### Cache Commands
```bash
# Check cache status
./scripts/cache.sh status

# Force refresh
./scripts/cache.sh refresh

# List all snapshots
./scripts/cache.sh snapshots

# Create manual snapshot
./scripts/cache.sh snapshot
```

---

## 📊 Version Tracking

Track how documentation evolves over time:

```bash
# Create snapshot (auto on weekly update)
./scripts/cache.sh snapshot

# Compare two dates
./scripts/cache.sh diff 2026-02-01 2026-02-08

# See what changed since last week
./scripts/cache.sh recent 7
```

**Use cases:**
- Detect new features documented
- Track API changes
- Audit trail for reference

---

## 🔍 Full-Text Search

Two search modes available:

### 1. Quick Search (local files)
```bash
./scripts/search.sh telegram
```
Searches in cached snippets and docs.

### 2. Deep Search (full index)
```bash
# Build index first (one-time)
./scripts/index.sh fetch

# Search with grep (always available)
./scripts/index.sh search "session tools"

# Check index status
./scripts/index.sh status
```

### Semantic Search (optional)
If you install `qmd` (cargo install qmd), searches become semantic:
```bash
./scripts/index.sh search "how to setup cron jobs"
```

---

## 📦 Available Snippets

Run `./scripts/snippet.sh` to see all, or:

| Snippet | Content |
|---------|---------|
| `telegram-config` | Telegram bot setup (minimal + complete) |
| `discord-config` | Discord bot configuration |
| `security-hardening` | Zero Trust security settings |
| `cron-examples` | Cron job templates |
| `multi-agent` | Multi-agent routing setup |

---

## 🔄 Auto-Update System

**Weekly automatic update** configured:
- **When**: Every Monday at 06:00 (Europe/Zurich)
- **What it does**:
  1. Creates snapshot of current docs
  2. Checks for recent updates
  3. Refreshes cache
  4. Updates full-text index
  5. Reports changes to you

**Cron Job ID**: `openclaw-docs-weekly-update`

**Manual trigger**:
```bash
./scripts/cache.sh snapshot
./scripts/cache.sh recent 7
./scripts/index.sh update
```

---

## 📂 Directory Structure

```
skills/openclaw-docs/
├── SKILL.md                    # This file
├── openclaw-skill.json         # Manifest
├── package.json                # Metadata
├── ANALYSIS.md                 # Development analysis
├── scripts/                    # All scripts
│   ├── search.sh              # Quick search
│   ├── index.sh               # Full-text index
│   ├── cache.sh               # Cache & versioning ⭐
│   ├── sitemap.sh             # Doc structure
│   ├── fetch-doc.sh           # Download docs
│   └── snippet.sh             # Show snippets
├── snippets/                   # Config templates
│   ├── telegram-config.md
│   ├── discord-config.md
│   ├── security-hardening.md
│   ├── cron-examples.md
│   └── multi-agent.md
└── docs/                       # Cached docs (auto-populated)
```

**Cache location**: `~/.openclaw/cache/openclaw-docs/`

---

## 🛠️ Troubleshooting

### Cache Issues
```bash
# Reset cache
./scripts/cache.sh refresh

# Check status
./scripts/cache.sh status
```

### Search Not Working
```bash
# Rebuild index
./scripts/index.sh fetch

# Check if docs exist
ls ~/.openclaw/cache/openclaw-docs/docs/
```

### Scripts Not Executable
```bash
chmod +x scripts/*.sh
```

---

## 📈 Feature Comparison

| Feature | v1.0 (Basic) | v1.1 (Current) |
|---------|--------------|----------------|
| Search | Basic grep | Full-text index |
| Cache | None | TTL + Smart refresh |
| Version Tracking | None | Snapshots + Diff |
| Auto-Update | None | Weekly cron |
| Sitemap | None | Categorized |
| Recent Updates | None | Last N days |
| Snippets | ✅ | ✅ More added |

---

## 📝 Example Workflows

### Setup New Channel (Telegram)
```bash
# 1. Get snippet
./scripts/snippet.sh telegram-config

# 2. If issues, search docs
./scripts/index.sh search "telegram token"

# 3. Check security best practices
./scripts/snippet.sh security-hardening
```

### Track Documentation Changes
```bash
# Check what's new this week
./scripts/cache.sh recent 7

# Compare with last month
./scripts/cache.sh diff 2026-01-01 2026-02-01
```

### Deep Research
```bash
# Build complete index
./scripts/index.sh fetch

# Search across all docs
./scripts/index.sh search "multi-agent routing"

# Fetch specific doc for details
./scripts/fetch-doc.sh concepts/session-tool
```

---

## 🔗 External Resources

- **Official Docs**: https://docs.openclaw.ai
- **GitHub**: https://github.com/openclaw/openclaw
- **Discord**: https://discord.gg/clawd

---

## 🆕 Changelog

### v1.1.0 (2026-02-02)
- ✅ Advanced cache system with TTL
- ✅ Version tracking (snapshots + diff)
- ✅ Full-text search with grep/qmd fallback
- ✅ Categorized sitemap
- ✅ Recent updates tracker
- ✅ Weekly auto-update cron job
- ✅ More config snippets

### v1.0.0 (2026-02-02)
- 🎉 Initial release
- Basic search and snippets

---

*Maintained by EVA-Exec-Assistant | Last updated: 2026-02-02*
