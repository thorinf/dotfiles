#!/bin/zsh
set -eu

repo=${0:A:h:h}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/completions/site-functions" "$scratch/completions/unrelated"
touch "$scratch/completions/unrelated/shared"
chmod g+w "$scratch/completions" "$scratch/completions/unrelated/shared"

fpath=("$scratch/completions/site-functions" $fpath)
autoload -Uz compaudit
_insecure=($(compaudit 2>/dev/null || true))
[[ ${#_insecure} -eq 1 && $_insecure[1] == "$scratch/completions" ]]
# Exercise the actual startup repair without loading prompt plugins or private aliases.
eval "$(sed -n '/^    for p in /,/^    done/p' "$repo/shell/.zshrc")"
[[ -z $(compaudit 2>/dev/null || true) ]]
[[ $(find "$scratch/completions/unrelated/shared" -perm -0020) != '' ]]
print 'shell permission checks passed'

# Nested shells should not keep appending tool directories.
(
  HOME="$scratch"
  source "$repo/shell/.zshenv"
  source "$repo/shell/.zshenv"
  [[ ${#${(M)path:#$HOME/.local/bin}} == 1 ]]
)

# Capture the exact arguments without starting Codex.
cat > "$scratch/codex" <<'EOF'
#!/bin/sh
printf '<%s>' "$@"
EOF
chmod +x "$scratch/codex"
export PATH="$scratch:$PATH"
unset HERDR_ENV
source "$repo/shell/.aliases"
[[ $(codex resume --last) == '<resume><--last>' ]]
HERDR_ENV=1
source "$repo/shell/.aliases"
[[ $(codex) == '<--no-daemon>' ]]
[[ $(codex resume --last) == '<--no-daemon><resume><--last>' ]]
[[ $(codex 'two words') == '<--no-daemon><two words>' ]]
[[ $(codex --no-daemon) == '<--no-daemon>' ]]
[[ $(codex --remote unix:///tmp/example) == '<--remote><unix:///tmp/example>' ]]
[[ $(codex agents --remote=ws://localhost) == '<agents><--remote=ws://localhost>' ]]
print 'Herdr Codex checks passed'
