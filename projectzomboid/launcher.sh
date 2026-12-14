#!/bin/sh
set -eu
export LC_ALL=C

for password in "${ADMIN_PASSWORD:-}" "${SERVER_PASSWORD:-}"; do
    case "$password" in
        ''|*[!a-zA-Z0-9._-]*) echo 'Set ADMIN_PASSWORD and SERVER_PASSWORD to nonempty values containing only letters, digits, dots, underscores, or hyphens.' >&2; exit 1;;
    esac
done
unset password

name=${SERVER_NAME:-projectzomboid}
case "$name" in
    *[!a-zA-Z0-9._-]*) echo 'Invalid SERVER_NAME' >&2; exit 1;;
esac

# Seed the join password before the first listener opens; keep the rest of the INI.
umask 077
config="$HOME/Zomboid"
mkdir -p "$config/Server"
ini="$config/Server/$name.ini"
tmp=$(mktemp "$ini.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
if [ -f "$ini" ]; then
    awk '!/^[[:space:]]*Password[[:space:]]*=/' "$ini" > "$tmp"
fi
printf 'Password=%s\n' "$SERVER_PASSWORD" >> "$tmp"
mv -f -- "$tmp" "$ini"
trap - EXIT

exec "$HOME/ZomboidDedicatedServer/start-server.sh" "-cachedir=$config" \
    -servername "$name" -adminusername admin -adminpassword "$ADMIN_PASSWORD"
