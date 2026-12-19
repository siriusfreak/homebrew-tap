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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.1/gleisdreieck-daemon-0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "a96d64b2217a494a68457e72b1c3a0c04f5a76b91b0320ed6c33711b7f98a249"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.1/gleisdreieck-daemon-0.2.1-x86_64-apple-darwin.tar.gz"
      sha256 "5d6316d7da23e85b27a2a5d82c55a41a6dae1f5bc6735048d621d22bc0f08b5a"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.1/gleisdreieck-daemon-0.2.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a83c9b089262d1a1032713418155ea3bd155f8ba283b99b24419f35a6e4d750a"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.2.1/gleisdreieck-daemon-0.2.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "dd8cd564d9064f9e85f284987fb160e29fd32d043e591c23fed74cba8ede551c"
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
