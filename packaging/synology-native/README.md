# Silo — Standalone Native Synology DSM 7.2+ Package (`.spk`)

Builds a **100% standalone, container-free Synology DSM 7.2+ `.spk`** package for Silo that installs and runs directly from **Synology Package Center** with **zero Docker / Container Manager dependency** and **strictly unprivileged `"run-as": "package"` execution**.

## Architecture Highlights

- **Unprivileged Native Execution (`conf/privilege`)**: Runs strictly as DSM's confined `silo` system internal user (`{"defaults": {"run-as": "package"}}`). Zero `root` lifecycle scripts and zero Docker socket requirements.
- **100% Offline Relocatable Bundle (`package.tgz`)**:
  - `bin/silo`: Single Go 1.27 server binary with embedded React 19 Web UI and `libvips` artwork pipeline.
  - `pgsql/`: Private relocatable PostgreSQL 18 + `pgvector` + `pg_stat_statements` initialized inside `/var/packages/silo/var/pgdata` and bound exclusively to a `0700` Unix socket in `/var/packages/silo/var/run` (`listen_addresses = ''`, never colliding with DSM's internal port `5432`).
  - `ffmpeg/`: Bundled `jellyfin-ffmpeg` 8 (`ffmpeg` + `ffprobe`) for direct play, remux, and transcoding.
  - `runtime/`: Self-contained shared library runtime (`patchelf` `PT_INTERP` + `DT_RPATH` to `/var/packages/silo/target/runtime/lib` with directory-mode `LOCPATH` UTF-8 locales, NSS modules, CA bundle, and Noto fonts) so binaries run identically across DSM 7.2 / 7.3 / 7.4 kernels (`>= 3.2.0`) without contaminating host `/bin/sh` via `LD_LIBRARY_PATH`.
  - **Lean Single-NAS Defaults**: Redis and Meilisearch remain off by default (`ENABLE_REDIS=false`, `ENABLE_MEILISEARCH=false`, `SILO_SEARCH_PROVIDER=postgres`).
- **First-Class DSM Desktop Integration**:
  - Native **Silo** app launcher icon in DSM Main Menu (`ui/config`, `dsmappname="com.liquidmonks.silo"`).
  - Automatic read-only media shared-folder ACL grant via DSM `data-share` (`WIZARD_UIFILES/install_uifile` + `conf/resource`).
  - Optional `video-driver` GPU group attachment for Intel Quick Sync / VA-API NAS models, while degrading cleanly on non-iGPU Ryzen models (such as DS1821+).

## Building & Verifying

```bash
# Build x86_64 native .spk (covers v1000, r1000, geminilake, apollolake, epyc7002, etc.)
SILO_SPK_VERSION=0.1.0-1 SILO_SPK_ARCH=x86_64 ./packaging/synology-native/build-spk.sh

# Run full 7-gate unprivileged lifecycle test inside a bare musl container
./packaging/synology-native/verify-mock-dsm.sh ./packaging/synology-native/dist/silo-0.1.0-1-x86_64.spk
```
