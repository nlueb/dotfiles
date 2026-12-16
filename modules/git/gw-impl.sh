# Worktree helper for the bare-repo layout created by `clone`.
# Prints the destination directory on stdout; the gw() shell function
# wrapping this performs the actual cd. All other output goes to stderr.

usage() {
  echo "usage: gw s|switch | c|create [name] | r|remove" >&2
  exit 1
}

msg() { printf '%s\n' "$*" >&2; }

pick() { fzf --height=40% --layout=reverse "$@"; }

die() {
  msg "gw: $*"
  exit 1
}

repo_root() {
  local common
  common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" \
    || die "not inside a git repository"
  dirname "$common"
}

worktree_for_branch() {
  git worktree list --porcelain | awk -v ref="refs/heads/$1" '
    /^worktree / { path = substr($0, 10) }
    $0 == "branch " ref { print path; exit }
  '
}

ensure_remote_tracking() {
  local branch="$1"

  if ! git show-ref --verify --quiet "refs/heads/$branch"; then
    return
  fi
  if ! git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
    return
  fi
  if [[ -n "$(git for-each-ref --format='%(upstream)' "refs/heads/$branch")" ]]; then
    return
  fi

  git branch --set-upstream-to="origin/$branch" "$branch" >&2
}

cmd_switch() {
  local root branch path
  root="$(repo_root)"

  # Newest committerdate first; dedupe keeps that newest entry per branch.
  # lstrip=3 drops refs/remotes/<remote>/; origin/HEAD becomes HEAD.
  branch="$(
    {
      git for-each-ref --format='%(committerdate:unix) %(refname:short)' refs/heads
      git for-each-ref --format='%(committerdate:unix) %(refname:lstrip=3)' refs/remotes
    } | sort -rn | awk '$2 != "HEAD" && !seen[$2]++ { print $2 }' \
      | pick --prompt='switch> '
  )" || die "no branch selected"

  ensure_remote_tracking "$branch"

  path="$(worktree_for_branch "$branch")"
  if [[ -z "$path" ]]; then
    path="$root/$branch"
    if git show-ref --verify --quiet "refs/heads/$branch"; then
      git worktree add "$path" "$branch" >&2
    else
      git worktree add --track -b "$branch" "$path" "origin/$branch" >&2
    fi
  fi

  printf '%s\n' "$path"
}

cmd_create() {
  local root branch path
  root="$(repo_root)"

  branch="${1:-}"
  if [[ -z "$branch" ]]; then
    read -rp "new branch name: " branch
  fi
  [[ -n "$branch" ]] || die "no branch name given"

  path="$root/$branch"
  git worktree add -b "$branch" "$path" >&2
  printf '%s\n' "$path"
}

cmd_remove() {
  local cur sel path branch ans
  repo_root >/dev/null
  cur="$(git rev-parse --show-toplevel 2>/dev/null || true)"

  # Bare entries have no branch line and drop out; the current worktree is
  # excluded so we never remove the directory we are standing in.
  # Sorted newest committerdate first via the ts lookup built from the
  # "date ..." lines.
  sel="$(
    {
      git for-each-ref --format='date %(committerdate:unix) %(refname)' refs/heads
      git worktree list --porcelain
    } | awk -v cur="$cur" '
      $1 == "date"  { ts[$3] = $2; next }
      /^worktree /  { path = substr($0, 10) }
      /^branch /    { if (path != cur) print ts[substr($0, 8)] "\t" path "\t" substr($0, 19) }
    ' | sort -rn | cut -f2,3 \
      | pick --prompt='remove> ' --delimiter='\t' --with-nth=2
  )" || die "no worktree selected"

  path="${sel%%$'\t'*}"
  branch="${sel#*$'\t'}"

  git worktree remove "$path" >&2
  msg "removed worktree $path"

  if ! git branch -d "$branch" >&2; then
    read -rp "branch '$branch' is not fully merged; force delete? [y/N] " ans
    if [[ "$ans" == [yY] ]]; then
      git branch -D "$branch" >&2
    fi
  fi
}

case "${1:-}" in
  s | switch)
    shift
    cmd_switch "$@"
    ;;
  c | create)
    shift
    cmd_create "$@"
    ;;
  r | remove)
    shift
    cmd_remove "$@"
    ;;
  *)
    usage
    ;;
esac
