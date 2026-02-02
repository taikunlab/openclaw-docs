# Security Hardening Configuration

## Zero Trust Baseline

```json
{
  "agents": {
    "defaults": {
      "sandbox": {
        "mode": "non-main",
        "scope": "session"
      }
    }
  },
  "channels": {
    "defaults": {
      "dmPolicy": "pairing",
      "groupPolicy": "allowlist"
    }
  }
}
```

## Full Security Lockdown

```json
{
  "agents": {
    "defaults": {
      "sandbox": {
        "mode": "all",
        "scope": "session",
        "workspaceAccess": "ro"
      }
    },
    "list": [
      {
        "id": "main",
        "sandbox": {
          "mode": "off"
        }
      }
    ]
  },
  "channels": {
    "telegram": {
      "dmPolicy": "pairing",
      "allowFrom": ["tg:YOUR_ID"],
      "groups": { "*": { "requireMention": true } }
    },
    "discord": {
      "dm": { "policy": "pairing", "allowFrom": ["YOUR_ID"] },
      "guilds": { "*": { "requireMention": true } }
    }
  },
  "commands": {
    "bash": false,
    "restart": false
  }
}
```

## Security Audit Commands
```bash
# Run security audit
openclaw security audit

# Check configuration
openclaw doctor

# Verify file permissions
ls -la ~/.openclaw/
```
