<div align="center">

# 🐚 herdr-terminal

**Ctrl+` opens a shell under your editor, and closes it again.**

[Install](#install) · [How it works](#how-it-works) · [Reference](#reference)

</div>

herdr-terminal is a [herdr](https://herdr.dev) plugin that gives every tab an integrated terminal in the style of VS Code's. Press Ctrl+` and the top-left pane of the current tab splits, with a shell opening below it in that pane's directory. Press it again, from any pane, and the shell closes.

- **One key, both ways.** The first press opens the terminal and focuses it; the next one closes it, wherever focus is.
- **Opens where you're working.** The shell starts in the directory the left pane is in, not wherever herdr was launched.
- **One per tab.** Every tab gets its own, and toggling one never touches another.
- **Survives restarts.** The terminal is found by its pane label, not an ID held in memory, so it is still recognised after herdr restarts.
- **Just the herdr CLI underneath.** It is an ordinary split pane, nothing proprietary to unwind.

## Install

Requires **herdr ≥ 0.7.0** and **[jq](https://jqlang.github.io/jq/)** on your `PATH`.

```sh
herdr plugin install danilolucasmd/herdr-terminal
```

<details>
<summary>Local development / pinning / non-interactive</summary>

```sh
# live edits from a clone
git clone https://github.com/danilolucasmd/herdr-terminal.git
herdr plugin link ./herdr-terminal

# pin a release with --ref, or install non-interactively with --yes
herdr plugin install danilolucasmd/herdr-terminal --ref <tag> --yes
```

`herdr plugin link` talks to a **running** herdr server, so launch herdr first.

</details>

Then bind the key in your `~/.config/herdr/config.toml`. herdr does not read key bindings from a plugin's manifest, so this part is yours:

```toml
[[keys.command]]
key = "ctrl+backtick"
type = "plugin_action"
command = "herdr-terminal.toggle"
description = "Toggle terminal under the left pane"
```

Run `herdr server reload-config` or restart herdr to pick it up.

## How it works

Each press reads `herdr api snapshot` once and looks at the focused tab:

| The tab has | Ctrl+` does |
| --- | --- |
| no pane labelled `terminal` | splits the pane at the tab's top-left corner downwards (70 / 30), opens a shell in its directory, focuses it and labels it `terminal` |
| a pane labelled `terminal` | closes it, whichever pane is focused |

herdr has no way to hide a pane, so closing really closes it, and the shell and anything running in it go with it. A `type = "popup"` command would leave the layout alone, but it floats modally in the middle of the screen rather than sitting under your editor.

The same toggle from the CLI:

```sh
herdr plugin action invoke toggle --plugin herdr-terminal
```

Any key works: change `key` in the binding above.

# Reference

## Environment variables

| Var | Default | Purpose |
| --- | --- | --- |
| `HERDR_TERMINAL_LABEL` | `terminal` | The pane label that marks the terminal. |
| `HERDR_TERMINAL_RATIO` | `0.7` | The share of the split the pane above keeps. |
| `HERDR_BIN_PATH` | `herdr` | The herdr binary to drive. |

## Troubleshooting

**Ctrl+` does nothing at all.** Check the binding from [Install](#install) is in your own `config.toml`; one in the plugin's manifest is ignored.

**Ctrl+` does nothing on a keyboard layout where ` is a dead key** (US international, ABNT2 and many European layouts). The chord starts an accent instead of reaching herdr. Make your terminal emulator send herdr the sequence it gets on a plain US layout, bound to the physical key. In Ghostty:

```
keybind = ctrl+backquote=csi:96;5u
```

**The terminal opened under the wrong pane.** It always splits the pane whose top-left corner is the tab's, which is the left pane in a left/right layout and the top one in a stacked layout.

## Trust & security

A herdr plugin is ordinary code that runs on your machine with your environment and can drive the full herdr CLI. This one calls `herdr api snapshot`, `herdr pane split`, `herdr pane rename` and `herdr pane close`, and the only pane it ever closes is the one labelled `terminal` in the focused tab. It is about 50 lines of POSIX sh; read them.

## Development

```sh
./tests/run.sh          # every fixture
./tests/run.sh close    # fixtures matching "close"
```

`run.sh` runs `bin/herdr-terminal` against the snapshots in [`tests/fixtures/`](./tests/fixtures) with a stub herdr that records every call, and compares them with what each fixture expects. It needs nothing but `jq`, so it runs in CI.

Adding a case is one JSON file with `name`, `snapshot` and `expected`. To capture a real snapshot to build one from:

```sh
herdr api snapshot | jq '.result.snapshot | {focused_tab_id, panes, layouts}'
```

The repo carries the `herdr-plugin` GitHub topic, which is what lists it in the herdr marketplace.

## License

[MIT](./LICENSE) © Danilo de Lucas
