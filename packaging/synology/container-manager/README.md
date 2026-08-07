# Run Silo on Synology via Container Manager (works today)

DSM 7.2 refuses to install unsigned third-party packages that run as root, and a
Docker-wrapper package needs root to reach `/var/run/docker.sock`. So the `.spk`
in the parent folder cannot be installed on a stock DSM without a Synology
signing key. This folder is the path that actually works: run the identical Silo
stack as a **Container Manager Project**.

## Option A — DSM UI

1. Install **Container Manager** from Package Center if it isn't already.
2. In File Station, create a folder for the project, e.g.
   `docker/silo` on your main volume.
3. Copy `docker-compose.yml` and `.env.example` (renamed to `.env`) from this
   folder into it. Edit `.env`: set `MEDIA_ROOT` to your library path and keep
   the generated `SECRET_KEY` (or replace it).
4. Container Manager → **Project** → **Create** →
   - Project name: `silo`
   - Path: the folder from step 2 (Container Manager reads its `.env`)
   - Source: "Use existing docker-compose.yml"
5. Build/run. First launch pulls the Silo, PostgreSQL, and Redis images.
6. Open `http://<nas-ip>:8090` and finish setup in Silo's admin UI.

## Option B — SSH (fastest)

```sh
# On the NAS over SSH (an admin account; sudo for docker):
sudo mkdir -p /volume1/docker/silo && cd /volume1/docker/silo

# Put docker-compose.yml here (scp it, or paste it), then create .env:
sudo tee .env >/dev/null <<'ENV'
MEDIA_ROOT=/volume1/media
MEDIA_CONTAINER_ROOT=/mnt/media
SILO_DATA_ROOT=/volume1/docker/silo
SILO_IMAGE=ghcr.io/silo-server/silo-server:latest
POSTGRES_USER=silo
POSTGRES_PASSWORD=silo
POSTGRES_DB=silo
POSTGRES_SHM_SIZE=2gb
POSTGRES_TUNE=auto
POSTGRES_TUNE_MEMORY=2GB
POSTGRES_TUNE_STORAGE=ssd
PORT=8090
JF_PORT=8096
ABS_PORT=13378
SECRET_KEY=REPLACE_WITH_openssl_rand_base64_48
ENV

# Generate and insert a secret if you didn't paste one:
sudo sed -i "s|REPLACE_WITH_openssl_rand_base64_48|$(openssl rand -base64 48 | tr -d '\n')|" .env

sudo docker compose up -d
```

Container Manager will then show the three containers under the `silo` project.

## Hardware transcoding

Intel Synology models with QuickSync expose `/dev/dri`. Uncomment the `devices:`
block in `docker-compose.yml` before starting to enable it. ARM models leave it
off (CPU transcoding).

## Why not the SPK?

The `.spk` is kept in the parent folder as a reference/prototype for a future
**signed** package or a **native (non-Docker)** build that wouldn't need root.
Until one of those exists, use this Project method.
