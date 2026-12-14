FROM docker.io/steamcmd/steamcmd:debian-trixie@sha256:ca082f3df920c2b8318af443080317d63c90b3a84dfafaedc337bab37443c14c AS download

ARG GAME_VERSION=public
RUN set -eu; \
    case "$GAME_VERSION" in ''|*[!a-zA-Z0-9._-]*) echo 'Invalid Steam branch' >&2; exit 1;; esac; \
    STEAM_PLATFORM=linux64 steamcmd +force_install_dir /opt/zomboid +login anonymous +app_update 380870 -beta "$GAME_VERSION" validate +quit; \
    test -x /opt/zomboid/start-server.sh

ARG PZ_EXPECTED_BUILD_ID
RUN set -eu; \
    cd /opt/zomboid; \
    build_id=$(sed -nE 's/^[[:space:]]*"buildid"[[:space:]]*"([1-9][0-9]*)"[[:space:]]*$/\1/p' steamapps/appmanifest_380870.acf); \
    case "$build_id" in ''|*[!0-9]*) echo 'Invalid or missing installed Steam build ID' >&2; exit 1;; esac; \
    if [ -n "${PZ_EXPECTED_BUILD_ID:-}" ] && [ "$build_id" != "$PZ_EXPECTED_BUILD_ID" ]; then \
      printf 'Expected Steam build %s, installed %s\n' "$PZ_EXPECTED_BUILD_ID" "$build_id" >&2; exit 1; \
    fi; \
    printf '{"steam_app_id":380870,"steam_build_id":"%s"}\n' "$build_id" > BUILD_INFO.json; \
    sed -i -E 's/"-Xmx[^"]*"/"-Xmx4g"/' ProjectZomboid64.json; \
    grep -qF -- '"-Xmx4g"' ProjectZomboid64.json

FROM docker.io/library/debian:trixie-slim@sha256:ab3b3c8c5159eebfca4376430132d53c4d425f869c765ecbe47177a030da575d

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates libstdc++6 tini && \
    rm -rf /var/lib/apt/lists/* && \
    useradd --uid 1000 --user-group --create-home steam && \
    install -d -o steam -g steam /home/steam/Zomboid /home/steam/.steam/sdk64 && \
    ln -s /home/steam/ZomboidDedicatedServer/linux64/steamclient.so /home/steam/.steam/sdk64/steamclient.so

COPY --from=download --chown=steam:steam /opt/zomboid/ /home/steam/ZomboidDedicatedServer/
COPY --chmod=755 launcher.sh /usr/local/bin/projectzomboid

ENV HOME=/home/steam
USER steam
WORKDIR /home/steam
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "/usr/local/bin/projectzomboid"]
