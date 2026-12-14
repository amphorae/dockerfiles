#!/bin/sh
set -eu
engine=${CONTAINER_ENGINE:-podman}
image=${1:?usage: smoke_test.sh IMAGE}
id=$("$engine" run -d -e ADMIN_PASSWORD=smoke-admin -e SERVER_PASSWORD=smoke-join \
    -e SERVER_NAME=pz-smoke "$image")
trap '"$engine" rm -f "$id" >/dev/null' EXIT

end=$(($(date +%s) + 300))
while [ "$(date +%s)" -lt "$end" ]; do
    [ "$("$engine" inspect --format '{{.State.Running}}' "$id")" = true ] || break
    logs=$("$engine" logs "$id" 2>&1)
    if printf '%s\n' "$logs" | grep -qiE 'SQLiteException|SteamCMD'; then
        break
    fi
    if printf '%s\n' "$logs" | grep -qF '*** SERVER STARTED' &&
        printf '%s\n' "$logs" | grep -qiE 'listening.*16261.*16262' &&
        "$engine" exec "$id" grep -Fxq 'Password=smoke-join' /home/steam/Zomboid/Server/pz-smoke.ini; then
        "$engine" exec "$id" cat /home/steam/ZomboidDedicatedServer/BUILD_INFO.json
        echo 'Server started on UDP 16261/16262 with the join password set.'
        "$engine" stop --time 30 "$id" >/dev/null
        exit 0
    fi
    sleep 2
done
"$engine" logs --tail 80 "$id" >&2
printf '%s\n' 'Project Zomboid failed the startup smoke test.' >&2
exit 1
