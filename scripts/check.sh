#!/bin/bash
# The checks from ci.yml that are quick enough to run before Claude stops. CI also does the production builds.
# Starts its own throwaway Postgres (with pgvector) and removes it afterwards, so it never touches a real database.
# Needs Ubuntu/Debian with postgresql-16 and postgresql-16-pgvector.
set -euo pipefail
cd "$(dirname "$0")/.."

PGBIN=${PGBIN:-/usr/lib/postgresql/16/bin}
if [ ! -x "$PGBIN/initdb" ] || [ ! -f /usr/share/postgresql/16/extension/vector.control ]; then
  echo "Missing Postgres 16 or pgvector. Install: apt-get install -y postgresql-16 postgresql-16-pgvector" >&2
  exit 1
fi

# Postgres refuses to run as root, and cloud sessions are root.
pg() { if [ "$(id -u)" = 0 ]; then (cd /tmp && runuser -u postgres -- "$@"); else "$@"; fi; }

DB=$(mktemp -d /tmp/pfpa-check.XXXXXX)
if [ "$(id -u)" = 0 ]; then chown postgres "$DB"; fi
cleanup() { pg "$PGBIN/pg_ctl" -D "$DB/data" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$DB"; }
trap cleanup EXIT

PORT=$(node -e 'const s=require("net").createServer().listen(0,"127.0.0.1",()=>{console.log(s.address().port);s.close()})')
pg "$PGBIN/initdb" -D "$DB/data" -U postgres -A trust >/dev/null
pg "$PGBIN/pg_ctl" -D "$DB/data" -l "$DB/log" -o "-p $PORT -k $DB -c listen_addresses=127.0.0.1" -w start >/dev/null
pg "$PGBIN/createdb" -h 127.0.0.1 -p "$PORT" -U postgres pfpa_test

# Always the throwaway database, whatever DATABASE_URL was. Empty RESEND_API_KEY: Prisma loads .env, and tests must not send mail.
export DATABASE_URL="postgresql://postgres@127.0.0.1:$PORT/pfpa_test?schema=public"
export NODE_ENV=test AUTH_SECRET=ci-dummy-secret-key-for-testing-only-32chars RESEND_API_KEY=

step() { echo "== $*"; "$@"; }
# npm writes node_modules/.package-lock.json on install, so an older one means the lockfile changed since.
[ node_modules/.package-lock.json -nt package-lock.json ] || step npm ci
E=sites/elvis-and-sons
[ $E/node_modules/.package-lock.json -nt $E/package-lock.json ] || step npm --prefix $E ci
step npx prisma generate
step npm run typecheck
step npm --prefix sites/elvis-and-sons run typecheck
step npm run db:deploy
step npm run db:drift
step npm test
echo "All checks passed."
