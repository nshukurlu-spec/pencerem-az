#!/usr/bin/env sh
# pencerem.az — Docker loglarını canlı izləmək üçün
# İstifadə: ./scripts/logs.sh        (bütün loglar)
#          ./scripts/logs.sh web    (yalnız access loglar)
#          ./scripts/logs.sh files  (host-dakı log faylları)
set -eu
cd "$(dirname "$0")/.."
if [ "${1:-}" = "files" ]; then
  mkdir -p logs
  touch logs/access.log logs/error.log
  tail -F logs/access.log logs/error.log
elif [ "${1:-}" = "web" ]; then
  docker compose logs -f --tail=200 pencerem | grep -E 'GET|POST|HEAD|healthz' || true
else
  docker compose logs -f --tail=200
fi
