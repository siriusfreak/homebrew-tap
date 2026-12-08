# Homebrew formula template (docs/DESIGN-v3-daemon.md section 9.1, D21; WP28). Rendered by scripts/release-daemon.sh
# into dist/daemon-v<ver>/homebrew/gleisdreieck-launcher.rb, for Formula/ of the tap siriusfreak/tap.
#
# The launcher is the only file OpenIDEA pins (`process:gleisdreieck-daemon`, path + hash). This formula installs the
# launcher-v1 release asset byte for byte and is practically never updated: no `revision` bumps, no rebuilds.
# `brew upgrade gleisdreieck-daemon` only replaces the engine (bin/gleisdreieckd), so the approval stays valid.
class GleisdreieckLauncher < Formula
  desc "Launcher of gleisdreieck-daemon, the Bazel indexing daemon for OpenIDEA"
  homepage "https://github.com/siriusfreak/gleisdreieck"
  version "1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/launcher-v1/gleisdreieck-daemon-launcher-aarch64-apple-darwin"
      sha256 "1ecb38bf6a7ab1ef2e7649d3bc1df7629676e9b09b14fc0beb86cf44841a155e"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/launcher-v1/gleisdreieck-daemon-launcher-x86_64-apple-darwin"
      sha256 "62aafcdecdf5ce2f9ca480b1fdbb2528cdb1a89909cd0eea542ca699c96a565d"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/launcher-v1/gleisdreieck-daemon-launcher-aarch64-unknown-linux-gnu"
      sha256 "649cc4874c011c33b805e1863cb06555e694eaf24d93ec0cbfa99b4cc82d0bc1"
    end
    on_intel do
      url "https://github.com/siriusfreak/gleisdreieck/releases/download/launcher-v1/gleisdreieck-daemon-launcher-x86_64-unknown-linux-gnu"
      sha256 "9bf822303abfacf8519fb130a06fab705f2ed7116f65cfa52e1358b966aae866"
    end
  end
  def install
    launcher = Dir["gleisdreieck-daemon-launcher-*"].first
    odie "launcher asset missing" if launcher.nil?
    bin.install launcher => "gleisdreieck-daemon"
    chmod 0755, bin/"gleisdreieck-daemon"
    # The engine: Homebrew's bin/ is group-writable (admin) by default, so the launcher refuses the engine linked next
    # to it (lookup rule 1, design section 3.1). Rule 3 looks at
    # realpath(launcher)/../libexec/gleisdreieck/gleisdreieckd, i.e. this keg: point it at the engine formula's opt/
    # path, which stays valid across `brew upgrade`.
    (libexec/"gleisdreieck").mkpath
    ln_sf HOMEBREW_PREFIX/"opt/gleisdreieck-daemon/bin/gleisdreieckd", libexec/"gleisdreieck/gleisdreieckd"
  end

  def caveats
    <<~EOS
      Install the engine too:  brew install siriusfreak/tap/gleisdreieck-daemon

      Install gleisdreieck-daemon first, then install or update the OpenIDEA plugin. If the plugin was
      installed first, re-select 'process:gleisdreieck-daemon' in Settings > Plugins.
    EOS
  end

  test do
    # With the engine formula installed the launcher runs it (print-meta, exit 0); without it, it prints the frozen
    # engine_missing line (exit 3). Either way it is one JSON line from the launcher-v1 binary.
    out = shell_output("#{bin}/gleisdreieck-daemon print-meta || true")
    assert_match(/"ok":true|"code":"engine_missing"/, out)
  end
end
