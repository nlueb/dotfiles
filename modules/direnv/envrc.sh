# One-shot direnv setup for the current directory: write .envrc with
# `use flake`, hide it from git status via repo-local info/exclude, and
# direnv-allow it. Running this by hand IS the trust decision, which is
# why the allow lives here and not in gw.

if [[ ! -e flake.nix ]]; then
  echo "envrc: no flake.nix in $PWD" >&2
  exit 1
fi

if [[ -e .envrc ]]; then
  echo "envrc: .envrc already exists, leaving it as is" >&2
else
  printf 'use flake\n' >.envrc
fi

if common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
  exclude="$common/info/exclude"
  mkdir -p "$common/info"
  if ! grep -qxF '.envrc' "$exclude" 2>/dev/null; then
    printf '.envrc\n' >>"$exclude"
  fi
fi

direnv allow
