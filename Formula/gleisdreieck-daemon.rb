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
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.1/gleisdreieck-daemon-0.1.1-aarch64-apple-darwin.tar.gz"
      sha256 "a341006907cde31c9c340eb0c071280bcb074e124fb59be012a3a9ba96a3d416"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.1/gleisdreieck-daemon-0.1.1-x86_64-apple-darwin.tar.gz"
      sha256 "985991003488a905d5261e68b8c448674da360d6b66992262ea555f39f3cc985"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.1/gleisdreieck-daemon-0.1.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5b699078307e78bf89c8375d4997a2ef3cb96239c93990e2d3422fc40992cd9d"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/daemon-v0.1.1/gleisdreieck-daemon-0.1.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d25159735f424207f535d5cc0aa7660be52d048d0fc43ec4d5283e728f978958"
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
