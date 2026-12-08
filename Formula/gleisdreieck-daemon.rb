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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.2/gleisdreieck-daemon-0.1.2-aarch64-apple-darwin.tar.gz"
      sha256 "895aa892bda39fdf6e60891bf9b8e7a3060b428c962a4ae330dd538176be8bc9"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.2/gleisdreieck-daemon-0.1.2-x86_64-apple-darwin.tar.gz"
      sha256 "c08f4e98626227d1e8da0b5bfb8680f25353aff08759382360e4ad9d4da83799"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.2/gleisdreieck-daemon-0.1.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "cb20ba337f13f2db573b1af455247538e80f18d3c4c36ae21a2348b495e319cd"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.2/gleisdreieck-daemon-0.1.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "0b6fec0c71ec27d4f8d5539008066a95aad882693396f9ce03b69fd0cb544700"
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
