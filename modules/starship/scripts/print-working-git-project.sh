# Get remote URL from origin, fall back to repo directory name
if REMOTE_URL=$(git remote get-url origin 2>/dev/null); then
    # Detect forge icon from remote URL host
    case "$REMOTE_URL" in
    *github.com*) ICON=" " ;;
    *gitlab.com*) ICON=" " ;;
    *) ICON="󰊢 " ;;
    esac

    # Strip protocol/host prefix:
    #   git@github.com:user/repo.git  -> user/repo.git
    #   https://github.com/user/repo.git -> user/repo.git
    #   ssh://git@gitlab.com/group/repo.git -> group/repo.git
    PATH_SEGMENT="$REMOTE_URL"
    PATH_SEGMENT="${PATH_SEGMENT#*://*/}" # strip https://host/ or ssh://host/
    PATH_SEGMENT="${PATH_SEGMENT#*:}"     # strip git@host:
    PATH_SEGMENT="${PATH_SEGMENT%.git}"   # strip .git suffix

    # Replace slashes with the chevron separator
    PROJECT="${PATH_SEGMENT//\// › }"
else
    # No remote: use the repo directory name
    ICON=""
    PROJECT="$(basename "$(git rev-parse --show-toplevel)")"
fi

echo "$ICON $PROJECT"
