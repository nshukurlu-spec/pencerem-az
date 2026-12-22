#!/usr/bin/env sh
# pencerem.az — Docker loglarını canlı izləmək üçün
# İstifadə: ./scripts/logs.sh        (bütün loglar)
#          ./scripts/logs.sh web    (yalnız access loglar)
set -eu
cd "$(dirname "$0")/.."
if [ "${1:-}" = "web" ]; then
  docker compose logs -f --tail=200 pencerem | grep -E 'GET|POST|HEAD|healthz' || true
else
  docker compose logs -f --tail=200
fi
