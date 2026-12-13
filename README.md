# Local Distroboxes

Run these commands from the repository root on the Silverblue host with
Bash, Podman and Distrobox. Images are built locally, not published.

## First setup

```sh
./build.sh
distrobox assemble create
distrobox enter dev
```

`arch/Containerfile` defines the shared tools and host command links.
`dev/Containerfile` extends `localhost/arch:latest` with development tools.
Add tools to the last package list in `dev/Containerfile` so Podman can
reuse the GDAL and Zed layer. Only change `arch/Containerfile` for tools
shared by all boxes. `distrobox.ini` exports Zed to the host app menu.
Podman, podman-compose and Flatpak run on the host, so install the commands
you use there.

## Update

After editing a Containerfile or pulling changes from Git:

```sh
./build.sh dev
```

To refresh the upstream Arch image first, run `podman pull docker.io/archlinux:latest`.
Podman reuses cached layers when their inputs haven't changed. To force a
full package refresh even when the upstream image hasn't changed:

```sh
podman build --no-cache -t localhost/arch:latest arch
podman build --no-cache -t localhost/dev:latest dev
```

Building doesn't change existing boxes. To try the image alongside `dev`:

```sh
distrobox create --name dev-test --image localhost/dev:latest
distrobox enter dev-test
# After exiting the test shell:
distrobox rm dev-test
```

Before replacing `dev`, save anything outside the shared home or mounted
storage that you want to keep. Replacement discards the old container's
writable layer. Close all `dev` sessions and run **on the host**:

```sh
distrobox assemble create --name dev --replace
distrobox enter dev
```

## Add a box

Create `<name>/Containerfile`, add the name to the default list in `build.sh`,
and add a `[<name>]` section using `image=localhost/<name>:latest` in
`distrobox.ini`. Build with `./build.sh <name>` or omit names to build all.
