#!/bin/sh

ports=$(
  { sshd -T 2>/dev/null || sudo -n sshd -T 2>/dev/null; } |
    awk 'tolower($1)=="port" {print $2}'
  grep -RhE '^[[:space:]]*Port[[:space:]]+' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null |
    awk '{print $2}'
)
ports=$(printf '%s\n' "$ports" | sort -nu | tr '\n' ' ')

ss -H -ltn |
  awk -v p=" $ports " '{
    addr=$4
    sub(/^.*:/,"",addr)
    if (index(p," " addr " ")) print addr
  }' |
  sort -nu |
  awk 'BEGIN { separator="" } { printf "%s%s", separator, $0; separator=", " }'
