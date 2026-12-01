# Savitri Linux Dedicated Server (Railway + playit.gg)

Headless Unity dedicated server image for the Savitri game repo. The Android
client build stays in `idofone3/Savitri` and is not used here.

## Networking stack

The game repo now uses **Netcode for GameObjects 2.14.0 + Unity Transport 2.6.0**
over UDP. The night joystick scene has a `NetworkManager` whose bootstrap starts
`NetworkManager.StartServer()` automatically under `UNITY_SERVER` and reads the
port from `-port 7777`. Players use the Joystick Pack stick and the on-screen
jump button; player movement is synchronized via `NetworkTransform`.

This image runs that dedicated-server build. It does not contain the Android
client or any APK.

## Scope

Player transforms and jumping are networked. Horror entities, collectibles, and
win conditions still need to be converted to `NetworkVariable`/RPCs in the game
repo as later work.

## How the pieces fit

- `idofone3/Savitri` → Android client (`.github/workflows/build-android.yml`).
- `idofone3/Savitri` → Linux server binary
  (`.github/workflows/build-linux-server.yml`, method
  `DedicatedServerBuild.Perform`). It publishes a `server-latest` GitHub
  release containing `server-linux.tar.gz`.
- This repo → Dockerfile downloads that public artifact, installs the
  playit.gg agent, and runs the Unity server on UDP `7777`.
- Railway runs the container. Railway does **not** support inbound UDP, so
  players connect through the playit.gg UDP tunnel address, not the Railway
  domain.

## Build the server binary

1. In `idofone3/Savitri`, go to **Actions → Build Linux Dedicated Server →
   Run workflow**, or push a `v*` tag.
2. Wait for the workflow to publish the `server-latest` release.
3. Verify the asset exists:
   `https://github.com/idofone3/Savitri/releases/download/server-latest/server-linux.tar.gz`

Unity license secrets (`UNITY_LICENSE`, `UNITY_EMAIL`, `UNITY_PASSWORD`) must
already exist on the game repo for this step.

## Deploy to Railway

1. Railway dashboard → **New Project → Deploy from GitHub repo** → select
   `idofone3/Savitri-Dedicated-Server`.
2. Railway detects the root `Dockerfile` and `railway.json`.
3. Add service variables in Railway (never in this repo):
   - `SERVER_PORT` = `7777`
   - `SECRET_KEY` = your playit.gg agent secret key
4. Deploy. Logs should show `Starting playit.gg UDP agent` followed by the
   Unity server starting on UDP 7777.

To deploy the prebuilt image from GHCR instead, set the Railway image source to
`ghcr.io/idofone3/savitri-dedicated-server:latest` (the package is made public
by the image workflow).

## playit.gg UDP tunnel

1. Create an agent at `https://playit.gg` and copy its secret key.
2. In the playit dashboard add a tunnel:
   - Protocol: **UDP**
   - Local address: `127.0.0.1`
   - Local port: `7777`
3. Put the agent secret in the Railway variable `SECRET_KEY`.
4. Give players the generated `.playit.gg` address and port. The Unity client
   netcode must connect to that address.

No inbound Railway port or TCP proxy is needed — playit connects outbound.

## Local test

```bash
docker build -t savitri-server .
docker run --rm -p 7777:7777/udp \
  -e SECRET_KEY=YOUR_PLAYIT_SECRET \
  savitri-server
```

Replace `YOUR_PLAYIT_SECRET` at runtime; do not put it in files or commits.

## Ports

| Port | Protocol | Purpose |
| --- | --- | --- |
| 7777 | UDP | Game transport (inside container, via playit tunnel) |

## Secrets policy

No API keys, credentials, Unity license files, or playit tokens are stored in
this repository. All secrets are Railway service variables or GitHub Actions
secrets.
