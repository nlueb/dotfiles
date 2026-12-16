# Get subdirectory relative to repo root (includes trailing slash)
PREFIX="$(git rev-parse --show-prefix)"
PREFIX="${PREFIX%/}" # strip trailing slash

# Exit if at repo root (starship hides the module)
if [ -z "$PREFIX" ]; then
    exit 1
fi

# Replace slashes with spaced slashes
PREFIX="${PREFIX//\// / }"
echo "$PREFIX"
