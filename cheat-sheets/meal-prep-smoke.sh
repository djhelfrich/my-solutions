#!/usr/bin/env bash
# Stop old meal-prep smoke servers, then start a fresh one on a copy of the database.
# Only bun processes listening on the smoke ports (3101, 3102) are stopped; 3000 and 3001 are left alone.
set -euo pipefail

APP=/Users/davidhelfrich/Documents/Professional/work/DigitalEnthusiast/Entities/djhelfrich/meal-prep
DIR=/tmp/mp-smoke
PORT=3101

pids=$(lsof -a -c bun -t -iTCP:3101-3102 -sTCP:LISTEN || true)
if [ -n "$pids" ]; then
  echo "Stopping old smoke server(s): $pids"
  kill $pids
  sleep 1
fi

rm -rf "$DIR"
mkdir "$DIR"
cp "$APP/meal-prep.db" "$DIR/"
ln -s "$APP/node_modules" "$APP/assets" "$DIR/"
cd "$DIR"
PORT=$PORT exec bun run "$APP/server.ts"
