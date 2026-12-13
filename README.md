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

### Update / Uninstall

```bash
brew upgrade franchialan/tap/auditlog
brew uninstall auditlog && brew untap franchialan/tap
```
