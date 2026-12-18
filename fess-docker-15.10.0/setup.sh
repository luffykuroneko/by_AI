#!/usr/bin/env bash
# Prepare .env from the old ZIP Fess cipher key (never prints the key),
# check Docker/Compose and ports, and validate the Compose files.
# Usage: ./setup.sh /path/to/fess-14.19.2 [--up]
set -euo pipefail
cd "$(dirname "$0")"

OLD_DIR="${1:-}"
if [ -z "$OLD_DIR" ]; then
  echo "usage: $0 /path/to/fess-14.19.2 [--up]" >&2
  exit 2
fi
CONF="$OLD_DIR/app/WEB-INF/classes/fess_config.properties"
if [ ! -r "$CONF" ]; then
  echo "not readable: $CONF" >&2
  exit 1
fi

KEY="$(sed -n 's/^app\.cipher\.key[[:space:]]*=[[:space:]]*//p' "$CONF" | tail -n 1 | tr -d '\r')"
case "${#KEY}" in
  16|24|32) ;;
  *)
    echo "app.cipher.key length is ${#KEY}; Fess 15.10 requires 16, 24 or 32 bytes." >&2
    echo "Do not change it casually: saved passwords were encrypted with the old key." >&2
    exit 1
    ;;
esac
if [ "$KEY" = "___change__me___" ]; then
  echo "warning: old key is the shipped default. Keeping it so restored passwords decrypt;" >&2
  echo "         treat .env and the *.bulk backups as confidential." >&2
fi

umask 077
printf 'FESS_CIPHER_KEY=%s\n' "$KEY" > .env
chmod 600 .env
echo ".env written (mode 600, key not printed)"

docker --version
docker compose version

if [ -r /proc/sys/vm/max_map_count ]; then
  MMC="$(cat /proc/sys/vm/max_map_count)"
  echo "vm.max_map_count=$MMC"
  if [ "$MMC" -lt 262144 ]; then
    echo "warning: OpenSearch needs vm.max_map_count >= 262144; it may fail to start." >&2
    echo "         fix: sudo sysctl -w vm.max_map_count=262144" >&2
    echo "         persist: echo 'vm.max_map_count=262144' | sudo tee /etc/sysctl.d/99-opensearch.conf" >&2
  fi
fi

for p in 8081 9200; do
  if command -v ss >/dev/null 2>&1 && ss -ltn "( sport = :$p )" | grep -q LISTEN; then
    echo "warning: port $p is already listening on this host" >&2
  fi
done

docker compose -f compose.yaml -f compose-opensearch3.yaml config -q
echo "compose config: OK"

if [ "${2:-}" = "--up" ]; then
  docker compose -f compose.yaml -f compose-opensearch3.yaml up -d
  docker compose -f compose.yaml -f compose-opensearch3.yaml ps
  echo "Fess (new): http://localhost:8081/  (first start can take a few minutes)"
else
  echo "not started. To start: $0 $OLD_DIR --up"
fi
