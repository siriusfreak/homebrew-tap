# siriusfreak/tap

Homebrew formulas for [gleisdreieck](https://github.com/siriusfreak/gleisdreieck), Bazel support for OpenIDEA.

| Formula | Installs |
|---|---|
| `gleisdreieck-launcher` | `gleisdreieck-daemon`, the small launcher that OpenIDEA starts and pins by hash (release `launcher-v1`; practically never updated) |
| `gleisdreieck-daemon` | `gleisdreieckd`, the engine of gleisdreieck-daemon (one release per `daemon-v<version>`), and `gopackagesdriver`, the shim through which gopls finds the Bazel packages driver of a synced workspace (since 0.1.4) |

```sh
brew install siriusfreak/tap/gleisdreieck-launcher siriusfreak/tap/gleisdreieck-daemon
```

Name both formulas on the command line (Homebrew only trusts formulas you name; `brew trust siriusfreak/tap` also
works). Install the daemon **before** the OpenIDEA plugin `gleisdreieck.bazel`; if the plugin came first, re-select
`process:gleisdreieck-daemon` in Settings › Plugins. `brew upgrade gleisdreieck-daemon` replaces only the engine, so
the IDE's approval stays valid.

Platforms: macOS 11+ (Apple silicon, Intel) and Linux x86-64/ARM64 with glibc 2.30+. The binaries are not signed by
Apple; Homebrew does not quarantine them.

Documentation: [installing gleisdreieck-daemon](https://github.com/siriusfreak/gleisdreieck/blob/main/docs/daemon-install.md),
[user guide](https://github.com/siriusfreak/gleisdreieck/blob/main/docs/user-guide.md). Licence: Apache-2.0.
