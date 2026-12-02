#!/bin/sh

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  docker compose ls -a --format json 2>/dev/null |
    python3 -c 'import json,sys; d=json.load(sys.stdin); running=sum(str(x.get("Status","")).startswith("running") for x in d); print(f"{running} running, {len(d)-running} stopped")'
fi
