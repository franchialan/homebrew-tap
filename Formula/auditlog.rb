class Auditlog < Formula
  desc "CLI and web viewer for SAP BTP Audit Log Service"
  homepage "https://github.com/franchialan/kyma-audit-log"
  url "https://github.com/franchialan/kyma-audit-log/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "b9cf85170b5d6776e2534c44ec68fc0ccc49122b8ad9166c4c4a9c55887eac58"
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

  def caveats
    <<~EOS
      auditlog needs a service binding file with your SAP BTP Audit Log credentials:

        {
          "url": "https://<your-auditlog-service>.cfapps.<region>.hana.ondemand.com",
          "tokenUrl": "https://<your-subdomain>.authentication.<region>.hana.ondemand.com",
          "clientId": "<your-client-id>",
          "clientSecret": "<your-client-secret>"
        }

      By default it reads ./servicebinding.json. Use -b to point elsewhere:

        auditlog get   -b ~/.config/auditlog/servicebinding.json
        auditlog serve -b ~/.config/auditlog/servicebinding.json

      Filter by time range (UTC, format YYYY-MM-DDTHH:MM:SS):

        auditlog get -b ~/.config/auditlog/servicebinding.json \\
          --time-from 2026-11-01T00:00:00 \\
          --time-to   2026-11-20T23:59:59 \\
          -o report.html
    EOS
  end

  test do
    assert_match "auditlog", shell_output("#{bin}/auditlog --help")
    assert_match version.to_s, shell_output("#{bin}/auditlog --version")
  end
end
