# Discord Bot Configuration

## Minimal Setup

```json
{
  "channels": {
    "discord": {
      "token": "YOUR_BOT_TOKEN"
    }
  }
}
```

## Complete Setup with Security

```json
{
  "channels": {
    "discord": {
      "token": "${DISCORD_BOT_TOKEN}",
      "dm": {
        "enabled": true,
        "policy": "pairing",
        "allowFrom": ["YOUR_DISCORD_ID"]
      },
      "guilds": {
        "GUILD_ID": {
          "requireMention": true,
          "channels": {
            "general": { "allow": true },
            "bot-commands": { "allow": true, "requireMention": false }
          }
        }
      },
      "historyLimit": 20,
      "allowBots": false
    }
  }
}
```

## Create Discord Bot
1. Go to https://discord.com/developers/applications
2. New Application → Bot
3. Copy token (reset if needed)
4. Enable Privileged Intents (Message Content)

## Invite Bot
OAuth2 → URL Generator:
- Scope: bot
- Permissions: Send Messages, Read Messages, etc.
