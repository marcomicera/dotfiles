#!/bin/sh

set -eu

repo=$1
app_support="$HOME/Library/Application Support"

# These files are rewritten or moved by their apps, so seed them as regular
# files and leave existing settings alone on repeat installs.
seed_file() (
    target=$1
    shift
    if [ -e "$target" ] || [ -L "$target" ]; then
        exit 0
    fi
    mkdir -p "$(dirname "$target")"
    staging=$(mktemp "$target.XXXXXX")
    trap 'rm -f "$staging"' EXIT
    "$@" > "$staging"
    cp -n "$staging" "$target"
)

start_dir="$HOME/git/work"
[ -d "$start_dir" ] || start_dir="$HOME"
seed_file "$app_support/agterm/settings.json" \
    /usr/bin/plutil -replace newSessionCustomDirectory -string "$start_dir" -o - "$repo/agterm/settings.json"

smartgit="$HOME/Library/Preferences/SmartGit"
for snapshot in "$repo"/git/smartgit/*/; do
    version=${snapshot%/}
    config="$smartgit/${version##*/}"
    # SmartGit will choose the Git executable and generate a machine ID locally.
    seed_file "$config/preferences.yml" sed '/^machineId:/d; /^  executable:/d' "$snapshot/preferences.yml"
    for name in tools.yml ui-config.yml; do
        seed_file "$config/$name" cat "$snapshot/$name"
    done
done

rectangle="$app_support/Rectangle"
# Rectangle renames the import file with a timestamp after applying it.
for imported in "$rectangle"/RectangleConfig[0-9]*.json; do
    [ ! -f "$imported" ] || exit 0
done
seed_file "$rectangle/RectangleConfig.json" cat "$repo/.config/rectangle/RectangleConfig.json"
