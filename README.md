# Dotfiles

Requires **Neovim 0.12+** (uses `vim.pack` and `vim.lsp.config`). On
Ubuntu/Debian the default `apt install neovim` may ship an older version —
`make apt` installs the upstream Linux Neovim archive into `~/.local/bin`
instead of relying on the distro package.

```bash
# install dependencies
make brew    # macOS
make apt     # Ubuntu/Debian

# stow dotfiles (restows repo versions into $HOME)
make install

# after first launching Neovim to install its plugins
make check

# first-time adoption of existing dotfiles into the repo
make adopt

# or manually:
stow -t ~ --adopt editor emacs ghostty lint nvim ruff shell starship tmux
stow -t ~ --restow editor emacs ghostty lint nvim ruff shell starship tmux
git status  # review and commit the adopted files
```

## Neovim highlighting

Run `:InstallParsers` once in Neovim to install and verify highlighting for
Bash, C++, CUDA, JSON, Python, TOML and YAML. This requires a C compiler,
curl, tar and Tree-sitter CLI 0.26.1 or later. The macOS bootstrap includes
the CLI. On Linux, install it separately before running the command.

## Herdr (optional)

Install Herdr and Python 3 (`brew install herdr python` on macOS). From this
checkout, link individual files so Herdr keeps session data in your home directory.

```sh
stow --no-folding -t "$HOME" --restow herdr
herdr config check
herdr
```

In a Herdr pane in this checkout, register the local layout plugin once.

```sh
herdr plugin link "$PWD/herdr/.config/herdr/layout-cycle" --enabled
herdr server reload-config
```

Press Ctrl+S, then Space to cycle layouts or Shift+Space to go backwards.
With two panes, Space toggles rows and columns. The plugin moves live panes
through a temporary tab. An interruption can leave a pane in that tab.

Press Ctrl+S, then Shift+M to mute or unmute agent sounds. Visual notifications
stay enabled. The shortcut changes `[ui.sound] enabled` in the linked config
and reloads it. Unmute to restore the tracked default. Lowercase m still zooms.

After Ctrl+S, use w to switch spaces, g to find an agent, Shift+G to create
a Git worktree, and ? to see the keymap. The Python popup (p) uses uv and
IPython when available and falls back to python3.

In Herdr panes, the shared shell aliases add `--no-daemon` to local Codex
launches so each agent inherits its own pane environment. Explicit `--remote`
connections pass through. Use `command codex` to bypass the wrapper.
