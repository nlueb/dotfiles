gw() {
  local dest
  dest="$(gw-impl "$@")" || return
  if [[ -n "$dest" ]]; then
    cd "$dest" || return
  fi
}

cdd() {
  local repo
  repo="$(cdd-impl)" || return
  cd "$repo" || return
  gw s
}

_gdstat() {
  { git diff --numstat "$@"
    [[ $# == 1 ]] && git ls-files -o --exclude-standard -z | xargs -0 grep -Ihc '^' /dev/null | awk '{s+=$1} END {print s, 0}'
  } | awk '{a+=$1; d+=$2} END {print a+0, d+0}'
}

_gdrow() {
  local a d e; read a d < <(_gdstat "${@:3}")
  local n=$((a - d)) w=$((a + d)) g=0 r=0 net
  ((w)) && g=$(( (a * 10 + w / 2) / w )) r=$((10 - g))
  if ((n > 0)); then net="\e[32m▲ $n"
  elif ((n < 0)); then net="\e[31m▼ $((-n))"
  else net="\e[2m= 0"; fi
  printf "  $1  %-8s \e[32m%7s \e[31m%7s  \e[32m%s\e[31m%s\e[0m%*s  $net\e[0m\n" \
    "$2" "+$a" "-$d" "${(l:g::■:)e}" "${(l:r::■:)e}" $((10 - g - r)) ""
}

_gds_default_base() {
  local ref
  for ref in refs/remotes/origin/HEAD "$(git config --get init.defaultBranch)" main master; do
    [[ -n "$ref" ]] || continue
    git rev-parse --verify --quiet "$ref^{commit}" && return
  done
  print -u2 "No default branch found. Use gds <base>."
  return 1
}

gds() {
  local base e workingIcon='' branchIcon='' totalIcon=''
  if [[ $OSTYPE == darwin* ]]; then
    workingIcon=''
    branchIcon=''
    totalIcon=''
  fi
  local target="${1:-}"
  [[ -n "$target" ]] || target=$(_gds_default_base) || return
  base=$(git merge-base "$target" HEAD) || return
  echo
  _gdrow "$workingIcon" working HEAD
  _gdrow "$branchIcon" branch $base HEAD
  printf '\e[2m  %s\e[0m\n' "${(l:46::─:)e}"
  _gdrow "$totalIcon" total $base
}

nd() {
  local view=DiffviewOpen
  [[ $# -gt 0 ]] && view="DiffMain $1"
  NVIM_DIFFVIEW=1 nvim -c "$view"
}

cr() {
  if [[ $# -gt 0 && $1 != -* ]]; then
    tuicr -r "$1..HEAD" "${@:2}"
  else
    tuicr -w "$@"
  fi
}
