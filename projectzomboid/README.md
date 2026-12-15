# Project Zomboid dedicated server

Like `../pzserver`, this image installs the Linux game with SteamCMD in a build stage and copies the install once into a Debian slim runtime. The final image runs as UID 1000 and contains neither SteamCMD nor a community Zomboid wrapper. Steam can still be used for multiplayer; the image never downloads game updates at startup.

```sh
podman build --platform linux/amd64 -t localhost/projectzomboid:custom .
sh smoke_test.sh localhost/projectzomboid:custom
```

Tini starts the stock `start-server.sh`. The smoke test uses a temporary save directory and publishes no ports.

**Before exposing the server**, mount a writable save directory at `/home/steam/Zomboid` and set `Password=<strong join password>` in `Server/projectzomboid.ini` on that volume. Leave the rest of any existing INI intact. The image does not read `SERVER_PASSWORD` or `ADMIN_PASSWORD` from the environment. On first boot, pass stock arguments `-servername projectzomboid -adminpassword <separate admin password>` after the image name. Arguments replace the default `-servername projectzomboid`.

The build downloads the public Steam branch. Use `--no-cache` to deliberately fetch the latest files. Deploy or roll back by image digest; back up saves separately before upgrades.

The [Project Zomboid workflow](../.github/workflows/build-projectzomboid.yml) builds and runs `smoke_test.sh` on the exact image it pushes. Before publishing, seed `ghcr.io/amphorae/projectzomboid` with a harmless placeholder, not the game image. Set the package to **Private** in GitHub Packages and give `amphorae/dockerfiles` Actions write access. The workflow refuses to build if the package is missing or its visibility cannot be verified as private, and checks visibility again at publish time.

The publish step logs the image tag and digest. Keep the package private and grant the deployment identity pull access before rollout.

On AKS, verify the saved INI has a join password before switching images. Keep the saves PVC at `/home/steam/Zomboid`. Unmount the install-cache PVC so it does not hide the baked files; do not delete the claim. The stock server uses UDP 16261 and 16262 and its default JVM settings. A local boot does not verify SQLite on Azure Files.
