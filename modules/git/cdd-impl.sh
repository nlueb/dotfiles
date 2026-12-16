# Pick a git repo under ~/dev with fzf, sorted by most recent commit on any
# ref. Prints the chosen directory on stdout; the cdd() shell function
# wrapping this performs the actual cd.

dev="$HOME/dev"

{
  fd -H -t d -d 4 '^\.bare$' "$dev" -x dirname
  fd -H -t d -d 4 '^\.git$' "$dev" -x dirname
} | sort -u | while IFS= read -r repo; do
  ts="$(git -C "$repo" for-each-ref --sort=-committerdate --count=1 \
    --format='%(committerdate:unix)' refs/heads refs/remotes 2>/dev/null || true)"
  printf '%s\t%s\n' "${ts:-0}" "$repo"
done | sort -rn | cut -f2 \
  | fzf --height=40% --layout=reverse --prompt='repo> '
