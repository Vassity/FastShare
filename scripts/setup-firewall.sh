#!/bin/sh
# Allows FastShare (default TCP 3847) strictly on private Home Wi-Fi / LAN subnets in ufw.
# Never opens FastShare to the public internet.
set -e

PORT="${1:-3847}"
case "$PORT" in
  ''|*[!0-9]*)
    echo "Usage: $0 [port 1-65535]" >&2
    exit 1
    ;;
esac
if [ "$PORT" -lt 1 ] || [ "$PORT" -gt 65535 ]; then
  echo "Invalid port: $PORT (expected 1-65535)" >&2
  exit 1
fi

if ! command -v ufw >/dev/null 2>&1; then
  echo "ufw is not installed — no firewall rule needed."
  exit 0
fi

echo "Allowing FastShare (TCP $PORT) on private Home Wi-Fi subnets only..."
sudo ufw allow from 192.168.0.0/16 to any port "$PORT" proto tcp comment 'FastShare Home Wi-Fi'
sudo ufw allow from 10.0.0.0/8 to any port "$PORT" proto tcp comment 'FastShare Home Wi-Fi'
sudo ufw allow from 172.16.0.0/12 to any port "$PORT" proto tcp comment 'FastShare Home Wi-Fi'
sudo ufw reload
echo "Done. FastShare is now reachable from phones on your Home Wi-Fi on port $PORT."
