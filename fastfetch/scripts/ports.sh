#!/bin/sh

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  ids=$(docker ps -q 2>/dev/null)
  if [ -n "$ids" ]; then
    docker inspect $ids 2>/dev/null |
      python3 -c 'import json,sys; d=json.load(sys.stdin); [print(n+" : "+", ".join(sorted(set(spec for spec,maps in ports.items() if maps for spec in [spec]), key=lambda s:(int(s.rsplit("/",1)[0]) if s.rsplit("/",1)[0].isdigit() else 999,s)))) for c in d if (ports:=c.get("NetworkSettings",{}).get("Ports")) for n in [c.get("Name","").lstrip("/")] if any(ports.values())]'
  fi
fi
