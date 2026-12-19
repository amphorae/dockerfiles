FROM docker.io/steamcmd/steamcmd:debian-trixie@sha256:3fcecda6c317b55a52e9473bb6a37cf0dc0b4067c0c8c644cf846388bdd6e8d8 AS download

# Renovate bumps this cache key to re-fetch the public Steam branch.
ARG STEAM_BUILD=27379959

# Use the 64-bit SteamCMD client for compatibility with GitHub-hosted builds.
RUN echo "Steam download cache key: $STEAM_BUILD" && \
    STEAM_PLATFORM=linux64 steamcmd +force_install_dir /opt/zomboid \
    +login anonymous +app_update 380870 validate +quit && \
    test -x /opt/zomboid/start-server.sh

FROM docker.io/library/debian:trixie-slim@sha256:110eb7328fd5fe79e6ffe98b9049db1d444f645f6978f5b3575aefdf998d4dea

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates libstdc++6 tini && \
    rm -rf /var/lib/apt/lists/* && \
    useradd --uid 1000 --user-group --create-home steam && \
    install -d -o steam -g steam /home/steam/Zomboid /home/steam/.steam/sdk64 && \
    ln -s /home/steam/ZomboidDedicatedServer/linux64/steamclient.so /home/steam/.steam/sdk64/steamclient.so

# Set ownership on copy so the game is stored once and SteamCMD stays in the builder.
COPY --from=download --chown=steam:steam /opt/zomboid/ /home/steam/ZomboidDedicatedServer/

ENV HOME=/home/steam
USER steam
WORKDIR /home/steam
# Forward shutdown to the stock launcher and its Java process group.
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "/home/steam/ZomboidDedicatedServer/start-server.sh"]
CMD ["-servername", "projectzomboid"]
