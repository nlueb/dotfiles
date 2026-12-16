DIR="$PWD"
DIR="${DIR/#"$HOME"/\~}"
DIR="${DIR//\// / }"
echo "$DIR"
