# Clone a repo as a bare repo into ~/dev/<name> with a worktree-friendly layout:
#   ~/dev/<name>/.bare   bare repository
#   ~/dev/<name>/.git    gitdir pointer, makes the root itself a valid git dir
#   ~/dev/<name>/<branch>/  worktrees, created by gw

url="${1:-}"
if [[ -z "$url" ]]; then
  echo "usage: clone <url>" >&2
  exit 1
fi

name="$(basename "$url" .git)"
root="$HOME/dev/$name"

if [[ -e "$root" ]]; then
  echo "clone: $root already exists" >&2
  exit 1
fi

mkdir -p "$root"
git init --bare --quiet "$root/.bare"
printf 'gitdir: ./.bare\n' >"$root/.git"

git -C "$root" remote add origin "$url"
git -C "$root" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git -C "$root" fetch origin
git -C "$root" remote set-head origin --auto

printf '%s\n' "$root"
