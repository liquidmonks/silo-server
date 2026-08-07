# Silo on Synology

Two ways to run Silo on a Synology NAS. **Use the Container Manager Project
method — it works on stock DSM today.** The `.spk` is an experimental prototype
that a stock DSM 7.2 will not install (see below).

## Recommended: Container Manager Project

Runs Silo's supported Docker Compose stack (Silo + PostgreSQL + Redis) as a
native Container Manager Project. No package, no root privileges, nothing to
sign. Full steps — UI and SSH — are in
[`container-manager/README.md`](container-manager/README.md).

Quick version:

1. Install **Container Manager** from Package Center.
2. Create a project folder, e.g. `/volume1/docker/silo`.
3. Copy [`container-manager/docker-compose.yml`](container-manager/docker-compose.yml)
   and [`container-manager/.env.example`](container-manager/.env.example) into it,
   rename the env file to `.env`, set `MEDIA_ROOT`, and generate a `SECRET_KEY`
   (`openssl rand -base64 48`).
4. Container Manager → **Project** → **Create** → point it at that folder, or
   `sudo docker compose up -d` over SSH.
5. Open `http://<nas-ip>:8090`.

## Experimental: DSM `.spk` package

> **Status: does not install on stock DSM 7.2.** DSM 7.2 refuses to install
> unsigned third-party packages that run as root, and a Docker-wrapper package
> needs root to reach `/var/run/docker.sock`. Package Center rejects it with
> *"runs with root privileges … contact the package developer to change the
> privilege settings."* The Trust Level setting only relaxes signature checks,
> not the root restriction. Making this installable requires either a Synology
> signing key or a native (non-Docker, non-root) redesign.

The package is kept as a reference/prototype and to keep the build tooling ready
for a future signed or native build. It wraps the same compose stack in DSM
Package Center lifecycle controls (install wizard, start/stop/status, uninstall).

> **Trademark.** Silo's code is AGPL-3.0, but the Silo name, logo, and wordmark
> are trademarks of Silo Media L.L.C. and are not covered by that license. This
> ships neutral placeholder icons, not the Silo logo. Publishing a Silo-branded
> package publicly needs written maintainer permission. See `TRADEMARK.md`.

### Build

```sh
cd packaging/synology
./build-spk.sh          # -> dist/silo-<version>-noarch.spk
```

Deterministic (fixed owner/mtime/sort). Override with `SILO_SPK_VERSION`,
`SILO_SPK_ARCH`, `OUT_DIR`, `SOURCE_DATE_EPOCH`. CI in
`.github/workflows/synology-spk.yml` lints the scripts, validates the wizard
JSON, and builds the archive on every change.

### Layout

```text
packaging/synology/
  container-manager/     # the method that actually works (compose + .env + docs)
  INFO.sh                # emits DSM INFO (version/arch patched at build time)
  conf/privilege         # run-as root (the reason stock DSM 7.2 blocks install)
  scripts/               # preinst, postinst, preuninst, postuninst,
                         #   start-stop-status, common (shared helpers)
  WIZARD_UIFILES/        # install_uifile, uninstall_uifile (DSM wizard JSON)
  package/               # payload extracted to the package target dir
    docker-compose.yml   #   Synology-adapted Silo stack
    env.example
  PACKAGE_ICON*.PNG      # neutral placeholder icons (72px, 256px)
  build-spk.sh           # deterministic archive builder
```

### Open questions for a real package

- Signed package (needs a Synology-issued key) vs. native binary SPK that runs
  without root and without Container Manager.
- If native: cross-compile Go and bundle/depend on FFmpeg, PostgreSQL, Redis per
  Synology architecture.
- Image reference policy: track `latest`, pin a digest, or follow tagged
  releases.
- Supported DSM versions and CPU architectures.
