# ---------------------------------------------------------------
# Stage 1 — Download Terraria Dedicated Server from terraria.org
# ---------------------------------------------------------------
FROM debian:trixie-slim AS download

ARG terraria_version=1458

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        wget \
        unzip && \
    rm -rf /var/lib/apt/lists/* && \
    wget -q https://terraria.org/api/download/pc-dedicated-server/terraria-server-${terraria_version}.zip -O /tmp/terraria.zip && \
    unzip -q -d /opt/terraria /tmp/terraria.zip && \
    mv /opt/terraria/${terraria_version}/Linux/* /opt/terraria/ && \
    rm -rf /opt/terraria/${terraria_version} /tmp/terraria.zip && \
    chmod +x /opt/terraria/TerrariaServer.bin.x86_64 && \
    # Pre-create writable Data directory for world saves
    mkdir -p /opt/terraria/Data && \
    # Pre-create ~/.local/share/Terraria/ for player data (favorites, settings)
    mkdir -p /home/terraria/.local/share/Terraria && \
    # Create user 'terraria' with home /home/terraria (matches K8s ConfigMap mount)
    useradd -m -s /bin/bash terraria && \
    chown -R terraria:terraria /opt/terraria /home/terraria

# ---------------------------------------------------------------
# Stage 2 — Minimal libc runtime packages (no binaries in repo)
# ---------------------------------------------------------------
FROM debian:trixie-slim AS libs

RUN apt-get update && \
    apt-get install -y --no-install-recommends libc6 libgcc-s1 && \
    rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------
# Stage 3 — Minimal scratch runtime, aligned with K8s StatefulSet
# ---------------------------------------------------------------
FROM scratch

# Copy Terraria game files (binary, Mono runtime DLLs, configs, lib64)
COPY --from=download /opt/terraria /opt/terraria

# Copy the terraria user's home directory (empty base for ConfigMap mount)
COPY --from=download /home/terraria /home/terraria

# Copy minimal C libraries from debian image
COPY --from=libs /lib/x86_64-linux-gnu/libc.so.6 /lib/x86_64-linux-gnu/libc.so.6
COPY --from=libs /lib/x86_64-linux-gnu/libm.so.6 /lib/x86_64-linux-gnu/libm.so.6
COPY --from=libs /lib/x86_64-linux-gnu/librt.so.1 /lib/x86_64-linux-gnu/librt.so.1
COPY --from=libs /lib/x86_64-linux-gnu/libdl.so.2 /lib/x86_64-linux-gnu/libdl.so.2
COPY --from=libs /lib/x86_64-linux-gnu/libpthread.so.0 /lib/x86_64-linux-gnu/libpthread.so.0
COPY --from=libs /lib/x86_64-linux-gnu/libgcc_s.so.1 /lib/x86_64-linux-gnu/libgcc_s.so.1
COPY --from=libs /lib64/ld-linux-x86-64.so.2 /lib64/ld-linux-x86-64.so.2

ENV INSTALL_DIR=/opt/terraria
ENV HOME=/home/terraria

# 'terraria' user has UID 1000 / GID 1000 (assigned by default in Stage 1)
# Scratch image has no passwd DB, so we must use numeric IDs.
USER 1000:1000
WORKDIR /opt/terraria

EXPOSE 7777

ENTRYPOINT ["./TerrariaServer.bin.x86_64"]
