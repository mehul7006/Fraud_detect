# Test tunnel (ngrok + nginx)

Lets the test phones reach the API on this PC from **any network** (mobile data, another Wi-Fi), without USB or `adb reverse`.

```
phone --HTTPS--> ngrok (public URL) --> fs-nginx --> fs-api:8080   (fsnet Docker network)
```

For testing only. Production uses `deploy/docker-compose.prod.yml` (Caddy + a real domain).

## One-time setup

1. Create a free account at ngrok.com.
2. Copy **Your Authtoken**, and under **Domains** claim the one free fixed domain (e.g. `something.ngrok-free.app`).
3. Put both in the repo's `.env` (git-ignored, never committed):
   ```
   NGROK_AUTHTOKEN=...
   NGROK_DOMAIN=something.ngrok-free.app
   ```

## Start / stop (from the repo root)

```
docker compose --env-file .env -f deploy/tunnel/docker-compose.tunnel.yml up -d
docker compose --env-file .env -f deploy/tunnel/docker-compose.tunnel.yml down
```

Check: `https://<NGROK_DOMAIN>/actuator/health` shows `{"status":"UP"...}`. Requests can be watched at http://127.0.0.1:4040 (this PC only).

## App build for the tunnel

Build with `--dart-define=API_BASE=https://<NGROK_DOMAIN>/api/v1`. The app (Flutter and the native background part) then uses the
tunnel everywhere; a phone that is already logged in switches over when the app is next opened.

## What is public

Same as production (`deploy/caddy/common.caddy`): only `/api/...` and `/actuator/health`. Admin pages, API docs and the other
actuator endpoints answer 404. nginx limits each client to 20 requests/s (bursts of 40) and uploads to 64 MB.

The fs-api container must be running (it is not started by this file).
