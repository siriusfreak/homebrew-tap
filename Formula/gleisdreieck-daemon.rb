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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.0/gleisdreieck-daemon-0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "da193c0dc8632be856114bc0a008a4d9794f4c6aef36d6c9b48ebfc26d31e2e1"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.0/gleisdreieck-daemon-0.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "e903b456a27f55f287803ac4f3dd3da0ed7745d6f1ea1833f21a93d13b28b8b6"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.0/gleisdreieck-daemon-0.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7ed94e9c988d29ee92cc3f7da1ecc54112fde3bb4d4720b71cf60abc726d9957"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.0/gleisdreieck-daemon-0.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "4dbaee6e7fba754826d2396f741d5e33fd6a4b47c62b21679af3dd3d48ee0459"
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
