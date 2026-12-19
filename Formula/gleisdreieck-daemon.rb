# Homebrew formula template (docs/DESIGN-v3-daemon.md sections 9.1 and 3.1 rule 1; WP28). Rendered by
# scripts/release-daemon.sh into dist/daemon-v<ver>/homebrew/gleisdreieck-daemon.rb for the tap siriusfreak/tap.
#
# Installs the engine `gleisdreieckd` (linked into $(brew --prefix)/bin for the CLI) and the gopls packages-driver
# shim `gopackagesdriver`. The launcher (formula
# gleisdreieck-launcher) finds it through its keg's libexec/gleisdreieck/gleisdreieckd ->
# opt/gleisdreieck-daemon link.
# Upgrading this formula never touches the launcher.
class GleisdreieckDaemon < Formula
  desc "Per-workspace Bazel indexing daemon for the gleisdreieck OpenIDEA plugin"
  homepage "https://github.com/siriusfreak/gleisdreieck"
  license "Apache-2.0"

  depends_on "siriusfreak/tap/gleisdreieck-launcher"

  on_macos do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.2/gleisdreieck-daemon-0.2.2-aarch64-apple-darwin.tar.gz"
      sha256 "7cb8b9b609f48a4b6dabe589622bb1f51fc1195caf4f1b96c4f4e7080beb44bf"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.2/gleisdreieck-daemon-0.2.2-x86_64-apple-darwin.tar.gz"
      sha256 "db4b0252421f520540e52a43bb71da46ce283f161e3d86c0b2bf97aeb35ecbbb"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.2/gleisdreieck-daemon-0.2.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "8ba21cc5a7bdf055e178f572dbfb93bc6cee268e95040c6ae2bb5130656748bc"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.2/gleisdreieck-daemon-0.2.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "388f825f6565bddd489a7690defa9fbd9b1f473d1bcbf4fe8bc71c37a592b805"
    end
  end

  def install
    bin.install "bin/gleisdreieckd"
    # gopls runs a `gopackagesdriver` found on PATH: this shim hands Bazel workspaces synced by gleisdreieck to their
    # .bazelbsp/gopackagesdriver.sh and answers NotHandled (go list) everywhere else.
    bin.install "bin/gopackagesdriver" if File.exist?("bin/gopackagesdriver")
  end

  def caveats
    <<~EOS
      Install gleisdreieck-daemon first, then install or update the OpenIDEA plugin. If the plugin was
      installed first, or OpenIDEA logs "gleisdreieck-daemon was not found on PATH" (it reads PATH from
      your login shell), choose #{HOMEBREW_PREFIX}/bin/gleisdreieck-daemon for 'process:gleisdreieck-daemon'
      in Settings > Plugins > Bazel (gleisdreieck) > Choose executable..., then run Bazel: Connect to Daemon.

      A running daemon picks up an upgraded engine by itself when it is idle (same pid, clients reconnect).
      Docs: https://github.com/siriusfreak/gleisdreieck/blob/main/docs/daemon-install.md
    EOS
  end

  test do
    assert_match "\"version\":\"#{version}\"", shell_output("#{bin}/gleisdreieckd print-meta")
    launcher = HOMEBREW_PREFIX/"bin/gleisdreieck-daemon"
    assert_match "\"version\":\"#{version}\"", shell_output("#{launcher} print-meta") if launcher.exist?
  end
end
