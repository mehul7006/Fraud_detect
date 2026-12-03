#!/usr/bin/env bash
# Local staging proof for deploy/ (roadmap 9.1). Run from deploy/:  bash staging/run_staging_proof.sh
# Brings up project fs-staging (ports 28080/28443), exercises it, backs up + restores, tests the monitor alert path,
# then tears everything down (containers, network, volumes). Never prints secret values.
set -uo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")/.."
C=(docker compose -f docker-compose.prod.yml -f staging/compose.staging-jar.yml --env-file staging/.env.staging --profile localdb)
H=staging.localhost; HTTPS="https://$H:28443"
CURL=(curl -sk -m 15 --resolve "$H:28443:127.0.0.1" --resolve "$H:28080:127.0.0.1")
log() { echo "== $*"; }

log "up"
"${C[@]}" up -d 2>&1 | tail -4
for i in $(seq 1 60); do
  s=$(docker inspect -f '{{.State.Health.Status}}' fs-staging-api-1 2>/dev/null); [ "$s" = healthy ] && break; sleep 5
done
log "api container health: $s after ~$((i*5)) s"
docker stats --no-stream --format '{{.Name}} mem {{.MemUsage}}' fs-staging-api-1 fs-staging-db-1 fs-staging-caddy-1

log "flyway"
docker exec fs-staging-db-1 sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -tAc "select count(*), max(version::int), bool_and(success) from flyway_schema_history where version is not null"'

log "public endpoints through Caddy (HTTPS, internal CA)"
"${CURL[@]}" -o /dev/null -w 'http :28080 -> %{http_code} %{redirect_url}\n' "http://$H:28080/actuator/health"
"${CURL[@]}" -w ' <- health %{http_code} %{time_total}s\n' "$HTTPS/actuator/health"
"${CURL[@]}" -D - -o /dev/null "$HTTPS/actuator/health" | grep -iE '^(strict-transport|x-frame|x-content|referrer|server):' | tr -d '\r'
for p in /actuator/info /actuator/env /v3/api-docs /swagger-ui.html /; do
  "${CURL[@]}" -o /dev/null -w "$p -> %{http_code}\n" "$HTTPS$p"
done
log "public pages for Google Play + admin page (must be 200, no login)"
for p in /privacy /terms /delete-account /public.css /admin/; do
  "${CURL[@]}" -L -o /dev/null -w "$p -> %{http_code} %{content_type}\n" "$HTTPS$p"
done

log "app flows"
python -I - "$HTTPS" <<'PY'
import json, ssl, sys, time, urllib.request, uuid, socket
base = sys.argv[1] + '/api/v1'
ctx = ssl._create_unverified_context()
# resolve staging.localhost to 127.0.0.1 for urllib
orig = socket.getaddrinfo
socket.getaddrinfo = lambda h, *a, **k: orig('127.0.0.1' if h == 'staging.localhost' else h, *a, **k)
def call(path, body=None, tok=None):
    r = urllib.request.Request(base + path, data=json.dumps(body).encode() if body is not None else None,
        headers={'Content-Type': 'application/json', **({'Authorization': 'Bearer ' + tok} if tok else {})})
    t = time.time()
    try:
        with urllib.request.urlopen(r, timeout=20, context=ctx) as x: return x.status, json.loads(x.read() or b'null'), time.time() - t
    except urllib.error.HTTPError as e: return e.code, e.read().decode()[:120], time.time() - t
email = f'staging-{uuid.uuid4().hex[:8]}@test.local'
s, r, dt = call('/auth/register', {'email': email, 'password': 'Fraud-Shield-9'}); print('register', s, f'{dt*1000:.0f} ms')
s, r, dt = call('/auth/login', {'email': email, 'password': 'Fraud-Shield-9'}); print('login', s, f'{dt*1000:.0f} ms'); tok = r['token']
s, r, _ = call('/scan/url', {'url': 'http://sbi-kyc-update.top/login', 'source': 'staging'}, tok); print('scan fake SBI', s, r.get('verdict'), r.get('impersonatedBrand'))
s, r, _ = call('/scan/url', {'url': 'https://www.irctc.co.in/', 'source': 'staging'}, tok); print('scan irctc', s, r.get('verdict'))
s, r, _ = call('/config/number-rules', None, tok); print('number-rules', s, [x['id'] for x in r['rules']])
s, r, _ = call('/config/blocklists?variant=play', None, tok); print('blocklists play', s, r.get('count'), r.get('categories'))
s, r, _ = call('/scan/message', {'text': 'Your SBI account will be blocked today, update KYC http://sbi-kyc.top/', 'consent': True}, tok); print('scan message', s, r.get('verdict'), r.get('category'))
s, r, _ = call('/devices', None, None); print('no token ->', s)
PY

log "backup + restore drill"
ENV_FILE=staging/.env.staging bash backup/pg_backup.sh 2>&1 | tail -3
dump=$(ls -1t staging/backups/fraudshield-*.dump | head -1)
ENV_FILE=staging/.env.staging bash backup/restore.sh "$dump" 2>&1 | tail -4

log "monitor: healthy, then forced failure (api stopped), then recovery"
python -I -c "
import http.server, threading, sys
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        n = int(self.headers.get('Content-Length', 0)); open('staging/alerts.log', 'ab').write(self.rfile.read(n) + b'\n')
        self.send_response(200); self.end_headers()
    def log_message(self, *a): pass
http.server.HTTPServer(('127.0.0.1', 28099), H).serve_forever()" &
hook=$!
sleep 1; rm -f staging/alerts.log staging/monitor.state
M=(env ENV_FILE=staging/.env.staging MONITOR_URL="$HTTPS/actuator/health" MONITOR_INSECURE=1 \
   MONITOR_STATE_FILE=staging/monitor.state ALERT_WEBHOOK_URL=http://127.0.0.1:28099/hook BACKUP_DIR=staging/backups)
# curl inside check.sh must reach staging.localhost: *.localhost resolves to 127.0.0.1 in curl
"${M[@]}" bash monitor/check.sh; echo "exit $?"
"${C[@]}" stop api 2>&1 | tail -1
"${M[@]}" bash monitor/check.sh; echo "exit $?"
"${M[@]}" bash monitor/check.sh; echo "exit $? (same problem again -> no second alert)"
"${C[@]}" start api 2>&1 | tail -1
for i in $(seq 1 40); do s=$(docker inspect -f '{{.State.Health.Status}}' fs-staging-api-1); [ "$s" = healthy ] && break; sleep 5; done
"${M[@]}" bash monitor/check.sh; echo "exit $?"
kill $hook 2>/dev/null
echo "alerts received by the dummy webhook:"; cat staging/alerts.log 2>/dev/null

log "teardown"
"${C[@]}" down -v --remove-orphans 2>&1 | tail -6
docker ps -a --filter name=fs-staging --format '{{.Names}}' | wc -l | sed 's/^/containers left: /'
docker volume ls --filter name=fs-staging -q | wc -l | sed 's/^/volumes left: /'
docker network ls --filter name=fs-staging -q | wc -l | sed 's/^/networks left: /'
