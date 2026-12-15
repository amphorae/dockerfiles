FROM docker.io/steamcmd/steamcmd:debian-trixie@sha256:ca082f3df920c2b8318af443080317d63c90b3a84dfafaedc337bab37443c14c AS download

# Renovate bumps this cache key to re-fetch the public Steam branch.
ARG STEAM_BUILD=27379959

# Use the 64-bit SteamCMD client for compatibility with GitHub-hosted builds.
RUN echo "Steam download cache key: $STEAM_BUILD" && \
    STEAM_PLATFORM=linux64 steamcmd +force_install_dir /opt/zomboid \
    +login anonymous +app_update 380870 validate +quit && \
    test -x /opt/zomboid/start-server.sh

FROM docker.io/library/debian:trixie-slim@sha256:ab3b3c8c5159eebfca4376430132d53c4d425f869c765ecbe47177a030da575d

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
