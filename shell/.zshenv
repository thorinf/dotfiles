export EDITOR=nvim
export VISUAL=nvim

typeset -U PATH path
export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:${PATH:-}"

if [[ -d "$HOME/.nvm/versions/node/current/bin" ]]; then
  export PATH="$HOME/.nvm/versions/node/current/bin:$PATH"
fi
if [[ -f "$HOME/.cargo/env" ]]; then
  source "$HOME/.cargo/env"
fi
