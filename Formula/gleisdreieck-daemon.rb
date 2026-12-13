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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.4/gleisdreieck-daemon-0.1.4-aarch64-apple-darwin.tar.gz"
      sha256 "e18a674220a9822bac0d9d550edb170387886eddb158b4ddbb60c546ef865b53"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.4/gleisdreieck-daemon-0.1.4-x86_64-apple-darwin.tar.gz"
      sha256 "dcde82dc4b82b556980cfb23d071729bb66a192a1fbc5ac0e4ecf80424d2e6fe"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.4/gleisdreieck-daemon-0.1.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9568555c149ae5747409b2b262867529b10a917d59b48d627b36eeee4667e57b"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.4/gleisdreieck-daemon-0.1.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "df04d50d7005708e88ff12eb872b2c83fd491a6aac1eeb8632423deea4f56e6d"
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
