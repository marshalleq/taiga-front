#!/usr/bin/env bash
# Starts the built image and checks it serves the app shell and its config.
set -euo pipefail
image=$1
name=smoke-front
trap 'docker logs "$name" 2>&1 | tail -20; docker rm -f "$name" >/dev/null' EXIT
docker run -d --name "$name" -p 127.0.0.1:18080:80 \
  -e TAIGA_URL=http://localhost:18080 \
  -e TAIGA_WEBSOCKETS_URL=ws://localhost:18080 \
  -e TAIGA_SUBPATH= \
  "$image" >/dev/null
base=http://127.0.0.1:18080
curl -s -o /dev/null --retry 30 --retry-delay 1 --retry-all-errors "$base/"

expect() {
  local want=$1 url=$2 got
  got=$(curl -s -o /dev/null -w '%{http_code}' "$url")
  [ "$got" = "$want" ] || { echo "FAILED: $url returned $got, expected $want"; exit 1; }
}

expect 200 "$base/"
expect 200 "$base/conf.json"
curl -s "$base/" | grep -q "TAIGA_VERSION" || { echo "FAILED: index.html missing TAIGA_VERSION"; exit 1; }
curl -s "$base/conf.json" | grep -q '"api"' || { echo "FAILED: conf.json missing api key"; exit 1; }
echo "Smoke test passed"
