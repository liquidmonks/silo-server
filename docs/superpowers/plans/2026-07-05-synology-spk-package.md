# Synology SPK package plan

Status: draft. Commands assume the repository root is the cwd.

## Purpose

Create a maintainable `.spk` distribution path for Silo so Synology DSM users can
install and manage Silo from Package Center while keeping Silo's existing Docker
deployment model intact.

This is planning work for an upstream discussion or issue before implementation.
The first implementation should be small enough to review and should avoid
changing Silo runtime behavior.

## Assumption to confirm

This plan assumes `.spk` means a Synology DSM package. If the requested package
format is Sandstorm `.spk` or another ecosystem, the packaging target changes and
this plan should be rewritten before code is added.

## Current state

- Silo's documented recommended deployment is Docker Compose.
- The default stack runs PostgreSQL, Redis, and the integrated Silo server.
- The Silo image is published to GHCR as `ghcr.io/silo-server/silo-server:latest`.
- The compose stack requires at least `MEDIA_ROOT` and `SECRET_KEY`, with optional
  port and data-root overrides.
- There is no current Synology, DSM, NAS, or `.spk` packaging path in this repo.
- No open upstream issue was found for Synology/DSM/SPK packaging during the
  initial triage.

## Recommended package shape

Start with a Docker-backed Synology package rather than a native binary package.

The SPK would install package metadata, lifecycle scripts, wizard UI files, and a
bundled Silo compose template. It would use Synology's container runtime to pull
and run the existing Silo, PostgreSQL, and Redis containers.

Reasons:

- It reuses Silo's supported deployment path.
- It avoids cross-compiling Go, bundling FFmpeg/libvips/PostgreSQL/Redis for
  multiple Synology architectures, and tracking DSM-specific native service
  differences in the first PR.
- It keeps Silo upgrades aligned with the upstream container image.
- It gives DSM users Package Center lifecycle controls without forking Silo's
  runtime architecture.

Native binary SPK can be a follow-up if maintainers want a package that does not
depend on Container Manager.

## Proposed repository layout

```text
packaging/synology/
  README.md
  INFO
  conf/
    privilege
    resource
  scripts/
    preinst
    postinst
    preuninst
    postuninst
    start-stop-status
  WIZARD_UIFILES/
    install_uifile
    uninstall_uifile
  package/
    docker-compose.yml
    env.example
  build-spk.sh
```

The exact file names may change after validating DSM 7 package requirements and
maintainer preference.

## Implementation sequence

1. Open an upstream discussion or issue.
   - Ask whether Synology packaging is welcome in this repo.
   - Confirm Docker-backed SPK versus native SPK.
   - Confirm supported DSM version, architecture policy, package name, and update
     expectations.

2. Add packaging skeleton only.
   - Add `packaging/synology/README.md`.
   - Add `INFO`, lifecycle script stubs, and a deterministic local build script.
   - Build a valid SPK archive with no runtime install behavior beyond a clear
     placeholder.

3. Add Docker-backed lifecycle behavior.
   - Generate or install a package-scoped environment file.
   - Start, stop, status, and uninstall through the DSM package scripts.
   - Keep media and data paths outside ephemeral package code paths.
   - Do not print secrets from generated environment files.

4. Add DSM install wizard fields.
   - Media path.
   - Data path.
   - Silo HTTP port.
   - Jellyfin compatibility port.
   - Audiobook compatibility port.
   - Secret key generation or operator-provided secret key.

5. Add local validation.
   - Validate SPK archive layout.
   - Validate shell scripts with `shellcheck` when available.
   - Build the archive in a Linux container so tar output is DSM-compatible.
   - Document manual DSM Package Center install testing.

6. Optional follow-ups.
   - GitHub Actions packaging artifact.
   - Package signing.
   - Release-channel handling for stable tags versus `latest`.
   - Native binary SPK proof of concept.

## Validation plan

- `make verify-local-paths`
- Packaging build script produces a deterministic `.spk` under a ignored output
  directory.
- Archive inspection confirms top-level `INFO`, `package.tgz`, `scripts/`, and
  `conf/` are present.
- Lifecycle scripts pass syntax checks.
- Manual install on DSM 7 confirms Package Center accepts the SPK.
- Start/stop/status correctly manage the Silo container stack.
- Uninstall leaves user data only when the DSM uninstall choice says to preserve
  data.

## Rollback and safety

- Keep all initial changes under `packaging/synology/` and docs.
- Do not change Silo server code or Docker Compose defaults in the first PR.
- Do not require secrets in tracked files.
- Treat data deletion as opt-in during uninstall.
- If the maintainer prefers an external packaging repo, preserve this branch as a
  fork-side prototype and move the packaging files there.

## Open questions

- Should the upstream repo own Synology packaging, or should it live in a
  `silo-synology-spk` companion repo?
- Should the SPK depend on Synology Container Manager, or should it fail with a
  clear message when container support is absent?
- Should the package track `latest`, a pinned image digest, or tagged Silo
  releases once releases exist?
- Which DSM versions and CPU architectures should be supported in the first
  pass?
- How should updates preserve local media path, data path, and secret key
  settings?

## Progress log

- 2026-07-05: Created fork-backed branch and drafted this plan after confirming
  the repo has Docker-first deployment, GHCR image references, no existing
  Synology/SPK packaging files, and no matching open upstream issue.
