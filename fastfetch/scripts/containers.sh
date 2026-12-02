#!/bin/sh

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  docker ps -a --format '{{json .}}' 2>/dev/null |
    python3 -c 'import json,sys; c=[json.loads(x) for x in sys.stdin if x.strip()]; running=sum(str(x.get("State","")).lower()=="running" for x in c); print(f"{running} running, {len(c)-running} stopped")'
fi
