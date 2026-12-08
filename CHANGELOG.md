# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.1]

### Fixed

- **Ctrl+` did nothing.** herdr ignores `[[keys.command]]` in a plugin manifest, so the binding never registered. It is gone from the manifest, and the README's install steps now add it to your own `config.toml`.

## [0.1.0]

### Added

- **Ctrl+` toggles a terminal under the left pane.** The first press splits the top-left pane of the focused tab and opens a shell below it, in that pane's directory, at 30% of its height. The next press closes it, whichever pane has focus. Each tab gets its own, found again by its pane label, so it survives a herdr restart.
