# Multi-Agent Routing Configuration

## Basic Multi-Agent Setup

```json
{
  "agents": {
    "list": [
      {
        "id": "personal",
        "default": true,
        "workspace": "~/.openclaw/workspace-personal"
      },
      {
        "id": "work",
        "workspace": "~/.openclaw/workspace-work"
      }
    ]
  },
  "bindings": [
    {
      "agentId": "personal",
      "match": { "channel": "telegram", "accountId": "personal" }
    },
    {
      "agentId": "work",
      "match": { "channel": "telegram", "accountId": "work" }
    }
  ]
}
```

## Multi-Agent with Different Access Levels

```json
{
  "agents": {
    "list": [
      {
        "id": "admin",
        "workspace": "~/.openclaw/workspace-admin",
        "sandbox": { "mode": "off" }
      },
      {
        "id": "family",
        "workspace": "~/.openclaw/workspace-family",
        "sandbox": {
          "mode": "all",
          "workspaceAccess": "ro"
        },
        "tools": {
          "allow": ["read", "sessions_list"],
          "deny": ["write", "exec"]
        }
      }
    ]
  }
}
```

## Inter-Agent Communication

```json
{
  "tools": {
    "agentToAgent": {
      "enabled": true,
      "allow": ["admin", "work"]
    }
  }
}
```

## Session Tools Usage

```javascript
// List all active sessions
sessions_list

// Send message to another agent
sessions_send(sessionKey, message)

// Spawn sub-agent for task
sessions_spawn(task, { label: "task-name" })
```
