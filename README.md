# Homebrew Tap — franchialan

Homebrew formulae for SAP BTP tools.

## auditlog

CLI and web viewer for the SAP BTP Audit Log Service. Source: [franchialan/kyma-audit-log](https://github.com/franchialan/kyma-audit-log).

### Install

```bash
brew tap franchialan/tap
brew install franchialan/tap/auditlog
```

### Configure credentials

Create a service binding file (for example `~/.config/auditlog/servicebinding.json`):

```json
{
  "url": "https://<your-auditlog-service>.cfapps.<region>.hana.ondemand.com",
  "tokenUrl": "https://<your-subdomain>.authentication.<region>.hana.ondemand.com",
  "clientId": "<your-client-id>",
  "clientSecret": "<your-client-secret>"
}
```

You can get these values from SAP BTP Cockpit → Service Instances → `auditlog-management` → Service Key.

### Usage

```bash
auditlog get   -b ~/.config/auditlog/servicebinding.json                 # print logs (last 30 days)
auditlog get   -b ~/.config/auditlog/servicebinding.json -o report.html  # export HTML report
auditlog serve -b ~/.config/auditlog/servicebinding.json                 # web UI at http://localhost:8080
auditlog --version
```

### Time range

Use `--time-from` and `--time-to` (UTC, format `YYYY-MM-DDTHH:MM:SS`). Logs can be retrieved for the **last 90 days** only.

Without the flags, `auditlog get` asks for the range in the terminal, showing the earliest date you can still retrieve (`YYYY-MM-DD` means the whole day; Enter keeps the default of the last 30 days):

```text
$ auditlog get -b ~/.config/auditlog/servicebinding.json -o report.html
Audit logs are retained for 90 days (earliest: 2026-09-14T18:56:24 UTC).
From [last 30 days]: 2026-11-10
To   [now]: 2026-11-11
Fetching 2026-11-10T00:00:00 → 2026-11-11T23:59:59 (UTC)
```

Scripts and cron jobs (no terminal) never ask. With flags:

```bash
BINDING=~/.config/auditlog/servicebinding.json

# Fixed range, exported as HTML
auditlog get -b $BINDING \
  --time-from 2026-11-01T00:00:00 \
  --time-to   2026-11-20T23:59:59 \
  -o report.html

# Last 24 hours (macOS)
auditlog get -b $BINDING \
  --time-from $(date -u -v-24H '+%Y-%m-%dT%H:%M:%S') \
  --time-to   $(date -u '+%Y-%m-%dT%H:%M:%S') \
  -o last-24h.csv

# Last 24 hours (Linux)
auditlog get -b $BINDING \
  --time-from $(date -u -d '24 hours ago' '+%Y-%m-%dT%H:%M:%S') \
  --time-to   $(date -u '+%Y-%m-%dT%H:%M:%S') \
  -o last-24h.csv
```

In `serve` mode, pick the range in the browser (date pickers in UTC and quick buttons), or open it pre-filled and loaded:

```bash
auditlog serve -b $BINDING \
  --time-from 2026-11-12T00:00:00 \
  --time-to   2026-11-13T23:59:59
```

### Update / Uninstall

```bash
brew upgrade franchialan/tap/auditlog
brew uninstall auditlog && brew untap franchialan/tap
```
