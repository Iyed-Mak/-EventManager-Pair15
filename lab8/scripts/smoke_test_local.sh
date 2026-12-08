#!/usr/bin/env bash
set -euo pipefail
# Local smoke helper (single-machine): runs Postgres + backend, serves frontend via nginx container.
# Useful to validate the Lab 8 stack without full 2-laptop/K8s setup.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

docker rm -f lab8-postgres lab8-backend lab8-frontend >/dev/null 2>&1 || true
docker network rm lab8-net >/dev/null 2>&1 || true
docker network create lab8-net >/dev/null

docker run -d --name lab8-postgres --network lab8-net \
  -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=dbpass123 -e POSTGRES_DB=eventsdb \
  -v lab8_pgdata:/var/lib/postgresql/data \
  postgres:15-alpine >/dev/null

docker build -t event-manager-backend:local . >/dev/null

docker run -d --name lab8-backend --network lab8-net -p 8000:8000 \
  -e POSTGRES_HOST=lab8-postgres -e POSTGRES_PORT=5432 \
  -e POSTGRES_DB=eventsdb -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=dbpass123 \
  event-manager-backend:local >/dev/null

# Frontend+nginx container (serves static files and proxies /events/ to backend container)
tmpconf=$(mktemp)
cat > "$tmpconf" <<'CONF'
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;
    location / { try_files $uri $uri/ /index.html; }
    location /events/ { proxy_pass http://lab8-backend:8000/events/; proxy_set_header Host $host; }
    location /participants/ { proxy_pass http://lab8-backend:8000/participants/; proxy_set_header Host $host; }
    location /health { proxy_pass http://lab8-backend:8000/health; proxy_set_header Host $host; }
}
CONF

docker run -d --name lab8-frontend --network lab8-net -p 8080:80 \
  -v "$ROOT/frontend/public:/usr/share/nginx/html:ro" \
  -v "$tmpconf:/etc/nginx/conf.d/default.conf:ro" \
  nginx:alpine >/dev/null

echo "Stack started."
echo "Frontend: http://localhost:8080/index.html"
echo "API health: http://localhost:8000/health"
