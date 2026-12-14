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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.5/gleisdreieck-daemon-0.1.5-aarch64-apple-darwin.tar.gz"
      sha256 "7adfe762be2cad16d18ea616b6cad9fcfa44424818bf235e3a5ea13e34067395"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.5/gleisdreieck-daemon-0.1.5-x86_64-apple-darwin.tar.gz"
      sha256 "ae598b4292e7a1cfafb86fe6d3856ed62b8e64efae7d237e7befda6b41550357"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.5/gleisdreieck-daemon-0.1.5-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a33ceddcb17110525e6df9b420d5eb6d21f9e957333b1cb958a5b8e7798cf1da"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.5/gleisdreieck-daemon-0.1.5-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "17b9e32ea05c6280d9991c02a9b69309e991e7529554d0b687dafde005ac0343"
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
      installed first, re-select 'process:gleisdreieck-daemon' in Settings > Plugins.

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
