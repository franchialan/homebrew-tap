# Homebrew Tap — franchialan

Homebrew formulae for SAP BTP tools.

## auditlog

CLI and web viewer for the SAP BTP Audit Log Service. Source: [franchialan/kyma-audit-log](https://github.com/franchialan/kyma-audit-log).

### Install

```bash
brew tap franchialan/tap
brew install auditlog        # "brew install audit-log" works too
```

### Configure credentials

Save the service binding as `~/.config/auditlog/servicebinding.json`. `auditlog` finds it automatically from any directory:

```json
{
  "url": "https://<your-auditlog-service>.cfapps.<region>.hana.ondemand.com",
  "tokenUrl": "https://<your-subdomain>.authentication.<region>.hana.ondemand.com",
  "clientId": "<your-client-id>",
  "clientSecret": "<your-client-secret>"
}
```

```bash
chmod 600 ~/.config/auditlog/servicebinding.json
```

You can get these values from SAP BTP Cockpit → Service Instances → `auditlog-management` → Service Key.

Lookup order: `-b <file>`, `$AUDITLOG_BINDING`, `./servicebinding.json`, then `~/.config/auditlog/servicebinding.json`.

### Web UI as a background service

Same experience as `docker compose up -d`: the dashboard stays up at **http://localhost:8080** and starts again when you log in. It only accepts connections from this machine, since it shows audit logs with your credentials. Pick the range, search, and filter by category or namespace in the browser. The dashboard reads the range in the background: records show up within seconds, and the namespace list keeps growing until the whole range is read (about 1.5 minutes for 4 busy hours, 15–20 minutes for 2 days).

```bash
brew services start auditlog
brew services info auditlog     # status
brew services stop auditlog
```

Logs: `$(brew --prefix)/var/log/auditlog.log`. If the service shows an error, check that the binding file exists and that port 8080 is free (`docker compose` uses it too). After `brew upgrade auditlog`, run `brew services restart auditlog`.

### Terminal

```bash
auditlog get -o report.html     # asks for the date range
auditlog serve                  # web UI in this terminal instead of the background
auditlog --version
```

Without `--time-from` / `--time-to`, `auditlog get` asks for the range and shows the earliest date you can still retrieve (logs are kept for **90 days**). `YYYY-MM-DD` means the whole day; Enter keeps the default of **the last hour** (busy subaccounts produce more than 10,000 records per hour, so ranges longer than a day print a warning):

```text
$ auditlog get -o report.html
Audit logs are retained for 90 days (earliest: 2026-09-14T18:56:24 UTC).
From [1 hour before To]: 2026-11-10
To   [now]: 2026-11-11
Fetching 2026-11-10T00:00:00 → 2026-11-11T23:59:59 (UTC)
```

Scripts and cron jobs (no terminal) never ask. For large ranges prefer `-o report.csv` or `-o report.json`: HTML reports over 20,000 records print a warning, since browsers can't open files of hundreds of MB. With flags (UTC, format `YYYY-MM-DDTHH:MM:SS`):

```bash
auditlog get --time-from 2026-11-10T00:00:00 --time-to 2026-11-11T23:59:59 -o report.html

# Last 24 hours (macOS)
auditlog get \
  --time-from $(date -u -v-24H '+%Y-%m-%dT%H:%M:%S') \
  --time-to   $(date -u '+%Y-%m-%dT%H:%M:%S') \
  -o last-24h.csv

# Only some Kubernetes namespaces (repeat -n or use commas; "-" = records without a namespace)
auditlog get -n tmlp -o tmlp.json
auditlog get -n northstar,northstar-system -o northstar.csv

# Web UI in the terminal, opened with a range already loaded
auditlog serve --time-from 2026-11-12T00:00:00 --time-to 2026-11-13T23:59:59
```

### Update / Uninstall

```bash
brew update && brew upgrade auditlog
brew services stop auditlog; brew uninstall auditlog && brew untap franchialan/tap
```

## License

The formulae in this tap are licensed under the [Apache License 2.0](LICENSE), the same license as [auditlog](https://github.com/franchialan/kyma-audit-log) and the [SAP-samples/kyma-runtime-samples](https://github.com/SAP-samples/kyma-runtime-samples) project it is based on.
