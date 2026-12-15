# Project Zomboid dedicated server

Like `../pzserver`, this image installs the Linux game with SteamCMD in a build stage and copies the install once into a Debian slim runtime. The final image runs as UID 1000 and contains neither SteamCMD nor a community Zomboid wrapper. Steam can still be used for multiplayer; the image never downloads game updates at startup.

```sh
podman build --platform linux/amd64 -t localhost/projectzomboid:custom .
podman run --rm -e ADMIN_PASSWORD=smoke-admin -e SERVER_PASSWORD=smoke-join \
  localhost/projectzomboid:custom
```

The run command is a local smoke test with disposable data and no published ports. Wait for `SERVER STARTED` and the UDP listener log, not just a zero exit status. Use distinct strong passwords for a real server; both accept letters, digits, dots, underscores and hyphens. `SERVER_NAME` defaults to `projectzomboid` and accepts the same characters. The launcher writes the join password before starting the server and preserves unrelated settings in the existing INI.

`GAME_VERSION` is a build argument (Steam branch, default `public`). Use `--build-arg PZ_EXPECTED_BUILD_ID=27379959` with the desired installed build ID to reject drift, not to select a historical build. Use `--no-cache` to deliberately fetch the current branch again. The installed ID is in `/home/steam/ZomboidDedicatedServer/BUILD_INFO.json`. Deploy or roll back by the published image digest; back up saves separately before upgrades.

The [Project Zomboid workflow](../.github/workflows/build-projectzomboid.yml) builds and runs `smoke_test.sh` on the exact image it pushes. Before publishing, set [`ghcr.io/amphorae/projectzomboid-aks`](https://github.com/amphorae/dockerfiles/pkgs/container/projectzomboid-aks) to **Private** in GitHub Packages and make sure `amphorae/dockerfiles` has Actions write access. Its `private-bootstrap` tag is a harmless placeholder, not a game image. The workflow refuses to build if the package is missing or its visibility cannot be verified as private, and checks visibility again at publish time.

The run summary records the Steam build ID, a unique tag, and the immutable image digest. Set the repository Actions variable `PZ_EXPECTED_BUILD_ID` if the build must match a particular release. Keep the package private and grant the deployment identity pull access before rollout.

On AKS, keep the saves PVC at `/home/steam/Zomboid`. Unmount the install-cache PVC so it does not hide the baked files; do not delete the claim. The standard ports are UDP 16261 and 16262. The JVM heap is capped at 4 GiB; the container needs additional memory for non-heap usage. A local boot does not verify SQLite on Azure Files.
