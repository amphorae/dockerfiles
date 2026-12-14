#!/bin/sh
set -eu
cd "$(dirname "$0")"

HOME=$(mktemp -d)
export HOME
trap 'rm -rf -- "$HOME"' EXIT
mkdir "$HOME/ZomboidDedicatedServer"
cat > "$HOME/ZomboidDedicatedServer/start-server.sh" <<'EOF'
#!/bin/sh
printf '%s\n' "$@" > "$HOME/args"
EOF
chmod +x "$HOME/ZomboidDedicatedServer/start-server.sh"
export ADMIN_PASSWORD=fixture-admin SERVER_PASSWORD=fixture-join SERVER_NAME=fixture
ini="$HOME/Zomboid/Server/fixture.ini"

sh launcher.sh
grep -Fxq 'Password=fixture-join' "$ini"
grep -Fxq -- "-cachedir=$HOME/Zomboid" "$HOME/args"
grep -Fxq 'fixture-admin' "$HOME/args"

# No final newline and duplicate password keys; preserve unrelated world settings.
printf 'Password=old\n Password =also-old\nPauseEmpty=true' > "$ini"
sh launcher.sh
printf 'PauseEmpty=true\nPassword=fixture-join\n' | cmp - "$ini"

rm "$HOME/args"
for invalid in ADMIN_PASSWORD= SERVER_PASSWORD= 'SERVER_PASSWORD=has space' 'SERVER_NAME=../other'; do
    if env "$invalid" sh launcher.sh >/dev/null 2>&1; then
        echo "Expected invalid setting to fail: ${invalid%%=*}" >&2
        exit 1
    fi
    test ! -e "$HOME/args"
done
printf 'PauseEmpty=true\nPassword=fixture-join\n' | cmp - "$ini"
