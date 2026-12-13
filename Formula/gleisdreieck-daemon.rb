# Homebrew formula template (docs/DESIGN-v3-daemon.md sections 9.1 and 3.1 rule 1; WP28). Rendered by
# scripts/release-daemon.sh into dist/daemon-v<ver>/homebrew/gleisdreieck-daemon.rb for the tap siriusfreak/tap.
#
# Installs only the engine `gleisdreieckd` (linked into $(brew --prefix)/bin for the CLI). The launcher (formula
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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.3/gleisdreieck-daemon-0.1.3-aarch64-apple-darwin.tar.gz"
      sha256 "acbc00c487fc60b98080bd417d6bbf72287c7179ef5d511341b8c149307a81fa"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.3/gleisdreieck-daemon-0.1.3-x86_64-apple-darwin.tar.gz"
      sha256 "a9352a793766cc4f5d6fb92369e9514f30459e30cd19554e208fecdb1a5eab88"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.3/gleisdreieck-daemon-0.1.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ae848711334f06b0f4963a0092652a16c93d972a5fec477a6ed861aa37ee4bb0"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.3/gleisdreieck-daemon-0.1.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "179ccaf749c5b0735dad071520b2d4b75a2b8dd44c62fab53fef0159bd0d2d34"
    end
  end

  def install
    bin.install "bin/gleisdreieckd"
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
