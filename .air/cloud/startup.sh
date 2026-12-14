#!/usr/bin/env bash
set -euo pipefail

healthcheck() {
  until curl -fs http://127.0.0.1:3000/ -H 'Host: preview.example.com' | grep -i '<!doctype html' >/dev/null; do
    if ! kill -0 "$server" 2>/dev/null; then
      cat /tmp/marko-dev.log >&2
      return 1
    fi
    sleep 1
  done
}

# npm ci rejects the missing optional platform entries in the lockfile.
npm install --no-save --prefer-offline --no-audit --no-fund
echo 'export default {server:{host:"0.0.0.0",allowedHosts:true}}' >node_modules/air-vite.mjs
nohup npm run dev -- dev --port 3000 --config node_modules/air-vite.mjs </dev/null >/tmp/marko-dev.log 2>&1 &
server=$!

if [[ ${AIR_STARTUP_MODE:-} == warmup ]]; then
  healthcheck
fi
