#!/usr/bin/env bash
set -euo pipefail

REQUESTS="${SPEEDTEST_REQUESTS:-10}"
URL="${SPEEDTEST_URL:-}"

usage() {
  cat <<'EOF'
Замер скорости загрузки по HTTP.

Использование:
  ./speedtest.sh [URL]
  SPEEDTEST_URL=https://example.com/image.jpg ./speedtest.sh

Переменные окружения:
  SPEEDTEST_URL       URL для загрузки (обязателен, если не передан аргументом)
  SPEEDTEST_REQUESTS  Количество последовательных запросов (по умолчанию: 10)

Пример:
  ./speedtest.sh https://cachefly.cachefly.net/10mb.test
  SPEEDTEST_URL=https://cachefly.cachefly.net/1mb.test SPEEDTEST_REQUESTS=5 ./speedtest.sh
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ -n "${1:-}" ]]; then
  URL="$1"
fi

if [[ -n "${2:-}" ]]; then
  REQUESTS="$2"
fi

if [[ -z "$URL" ]]; then
  echo "Ошибка: укажите URL аргументом или через SPEEDTEST_URL." >&2
  echo >&2
  usage
  exit 1
fi

if ! [[ "$REQUESTS" =~ ^[1-9][0-9]*$ ]]; then
  echo "Ошибка: SPEEDTEST_REQUESTS должно быть положительным целым числом." >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "Ошибка: curl не найден." >&2
  exit 1
fi

if ! command -v bc >/dev/null 2>&1; then
  echo "Ошибка: bc не найден." >&2
  exit 1
fi

total_bytes=0
total_time=0

echo "URL:      $URL"
echo "Запросов: $REQUESTS"
echo

for ((i = 1; i <= REQUESTS; i++)); do
  stats="$(curl -sL --fail -o /dev/null -w '%{time_total} %{size_download}' "$URL")"
  read -r req_time req_bytes <<<"$stats"

  total_time="$(echo "$total_time + $req_time" | bc -l)"
  total_bytes="$(echo "$total_bytes + $req_bytes" | bc -l)"

  req_mib="$(echo "scale=2; $req_bytes / 1048576" | bc -l)"
  printf "  #%d: %.3f с, %.2f МБ\n" "$i" "$req_time" "$req_mib"
done

avg_time="$(echo "scale=3; $total_time / $REQUESTS" | bc -l)"
total_mib="$(echo "scale=2; $total_bytes / 1048576" | bc -l)"
avg_mib="$(echo "scale=2; $total_mib / $REQUESTS" | bc -l)"
speed_mibs="$(echo "scale=2; $total_bytes / $total_time / 1048576" | bc -l)"

echo
printf "Среднее время запроса:  %s с\n" "$avg_time"
printf "Объём данных (всего):   %s МБ\n" "$total_mib"
printf "Объём данных (средний): %s МБ\n" "$avg_mib"
printf "Скорость:               %.2f МБ/с\n" "$speed_mibs"
