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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.6/gleisdreieck-daemon-0.1.6-aarch64-apple-darwin.tar.gz"
      sha256 "5b93424c944743b6831703d329c4881773266686d45ef665122a57173ce6f6ad"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.6/gleisdreieck-daemon-0.1.6-x86_64-apple-darwin.tar.gz"
      sha256 "dac1059b5f4e0b9c700c41b86cdeb60cf1cc26a4e6fa32bb9042a5e66450a3aa"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.6/gleisdreieck-daemon-0.1.6-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ad7998308d9f2e47da4f419288cf67971f557882c575c576752a124a0010c749"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.6/gleisdreieck-daemon-0.1.6-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a69ffdd3a70918f0a6339f50907fa34f67f199c27f7289124c11a02dd25fb7fd"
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
