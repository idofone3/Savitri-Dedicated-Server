# Deploy the dedicated server to Railway + playit.gg

Railway does not support inbound UDP. The container runs the Unity server on
UDP `7777` and a playit.gg agent that opens an outbound tunnel. Players connect
to the playit address, not the Railway domain.

## 1. Build the server binary

1. Open `idofone3/Savitri` on GitHub → **Actions → Build Linux Dedicated Server → Run workflow**.
2. Wait for the `server-latest` release to contain `server-linux.tar.gz`.
   Verify: `https://github.com/idofone3/Savitri/releases/download/server-latest/server-linux.tar.gz`

## 2. Get a playit.gg agent secret

1. Sign in at `https://playit.gg`.
2. Create an agent and copy its **secret key**.
3. In the playit dashboard add a tunnel **on that same agent**:
   - Protocol: **UDP**
   - Local address: `127.0.0.1`
   - Local port: `7777`
4. Note the generated address, e.g. `dismissed-panel.tun.ply.gg:32091`.
   Prefer the hostname over the raw IP (`147.185.221.221`) — playit can move the IP.

The Railway log line `playit connected; tunnels loaded ... tunnel_count=0` means
the agent connected but no tunnel is assigned to it. Create the tunnel on the
agent whose ID is printed in that log, not on a different/local agent.

## 3. Deploy on Railway

1. Railway dashboard → **New Project → Deploy from GitHub repo** → select
   `idofone3/Savitri-Dedicated-Server`.
2. Railway detects the root `Dockerfile` and `railway.json`.
3. Add service variables (never commit these):
   - `SERVER_PORT` = `7777`
   - `SECRET_KEY` = the playit agent secret from step 2
4. Deploy. Logs should show:
   - `Starting playit.gg UDP agent for localhost:7777`
   - Unity server starting on UDP `7777`

## 4. Connect clients

1. Build the Android APK or Windows client from `idofone3/Savitri`.
2. Launch the client, enter a name, then click **Connect**. Address/port default
   to the playit tunnel (`dismissed-panel.tun.ply.gg:32091`).
3. The room browser lists rooms with host name, members, and ping. One player
   clicks **Create Room**; others click **Join** on that room.
4. The host clicks **Start Game** in the room lobby. Gameplay unlocks for that
   room only. There is no local host mode.

## 5. Verify

- Two clients should spawn face to face at `X = -1.25` and `X = +1.25`.
- Walk/jump in one window — the other updates in realtime.
- If nothing appears: check Railway logs for the playit agent, confirm the
  tunnel points to UDP `7777`, and confirm both clients use the same playit address.

## Notes

- No inbound Railway port or TCP proxy is required.
- The server image never contains the Android client or an APK.
- No secrets, API keys, or playit tokens are stored in this repository.
