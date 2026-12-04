# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/thorin/.docker/bin"
# End of Docker Desktop section.

if [[ -f "/opt/homebrew/bin/brew" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

typeset -U path
path=(
  "$HOME/.local/bin"
  "$HOME/.npm-global/bin"
  $path
)

export PATH
