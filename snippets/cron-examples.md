# Cron Job Examples

## Daily Auto-Update

```bash
# Add cron job
openclaw cron add \
  --name "Daily Update" \
  --cron "0 6 * * *" \
  --tz "Europe/Zurich" \
  --session isolated \
  --message "Run updates and report"
```

## Periodic Health Check

```json
{
  "cron": {
    "jobs": [
      {
        "name": "health-check",
        "schedule": {
          "kind": "cron",
          "expr": "0 */4 * * *",
          "tz": "Europe/Zurich"
        },
        "payload": {
          "kind": "agentTurn",
          "message": "Check system health and report"
        },
        "sessionTarget": "isolated"
      }
    ]
  }
}
```

## Moltbook Monitoring

```json
{
  "cron": {
    "jobs": [
      {
        "name": "moltbook-check",
        "schedule": {
          "kind": "every",
          "everyMs": 3600000
        },
        "payload": {
          "kind": "agentTurn",
          "message": "Check Moltbook feed"
        }
      }
    ]
  }
}
```

## List All Cron Jobs
```bash
openclaw cron list
```

## Remove Cron Job
```bash
openclaw cron remove "job-name"
```
