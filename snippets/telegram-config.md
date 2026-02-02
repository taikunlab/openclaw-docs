# Telegram Bot Configuration

## Minimal Setup

```json
{
  "channels": {
    "telegram": {
      "botToken": "YOUR_BOT_TOKEN"
    }
  }
}
```

## Complete Setup with Security

```json
{
  "channels": {
    "telegram": {
      "botToken": "${TELEGRAM_BOT_TOKEN}",
      "dmPolicy": "pairing",
      "allowFrom": ["tg:YOUR_USER_ID"],
      "groups": {
        "*": { "requireMention": true },
        "-100GROUP_ID": {
          "requireMention": false,
          "allowFrom": ["@admin"]
        }
      },
      "historyLimit": 50,
      "mediaMaxMb": 5
    }
  }
}
```

## Environment Variable
```bash
export TELEGRAM_BOT_TOKEN="123456:ABC..."
```

## Get Bot Token
1. Message @BotFather on Telegram
2. Create new bot with `/newbot`
3. Copy the token

## Get User ID
Message @userinfobot on Telegram
