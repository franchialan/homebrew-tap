class Auditlog < Formula
  desc "CLI and web viewer for SAP BTP Audit Log Service"
  homepage "https://github.com/franchialan/kyma-audit-log"
  url "https://github.com/franchialan/kyma-audit-log/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "151aac23654bd15a8aefa70bd246a2f778ec030bdf499f58a7e14c1b739d3c71"
  license "Apache-2.0"
  head "https://github.com/franchialan/kyma-audit-log.git", branch: "main"

  depends_on "go" => :build

  def install
    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=v#{version}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  # "brew services start auditlog" runs the web UI at http://localhost:8080.
  # Restart only after a crash: a missing binding file exits with an error and
  # should show up in "brew services" instead of restarting in a loop.
  service do
    run [opt_bin/"auditlog", "serve"]
    keep_alive crashed: true
    log_path var/"log/auditlog.log"
    error_log_path var/"log/auditlog.log"
  end

  def caveats
    <<~EOS
      Save your SAP BTP Audit Log credentials as ~/.config/auditlog/servicebinding.json:

        {
          "url": "https://<your-auditlog-service>.cfapps.<region>.hana.ondemand.com",
          "tokenUrl": "https://<your-subdomain>.authentication.<region>.hana.ondemand.com",
          "clientId": "<your-client-id>",
          "clientSecret": "<your-client-secret>"
        }

      auditlog finds it automatically (or use -b /path/to/file, or $AUDITLOG_BINDING).

      Web UI in the background at http://localhost:8080 (this machine only):

        brew services start auditlog
        brew services stop auditlog

      In the terminal (asks for the date range; Enter = the last hour;
      logs are kept for 90 days):

        auditlog get -o report.html
        auditlog get --time-from 2026-11-10T00:00:00 --time-to 2026-11-11T23:59:59 -o report.html
        auditlog get -n tmlp -o tmlp.json    # only one Kubernetes namespace

      Long ranges without the 20,000-record limit: keep the logs in Postgres
      (loads the last 7 days once, then every 5 minutes only the new records;
      --exclude leaves out noisy records, see the README):

        auditlog serve --db-url postgres://user:pass@localhost:5432/auditlog --sync

      Service logs: #{var}/log/auditlog.log
    EOS
  end

  test do
    assert_match "auditlog", shell_output("#{bin}/auditlog --help")
    assert_match version.to_s, shell_output("#{bin}/auditlog --version")
  end
end
