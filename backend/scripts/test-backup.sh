#!/usr/bin/env bash
# Yerel veritabanını yedekler, ayrı bir veritabanına geri yükler ve satır sayılarını karşılaştırır.
set -euo pipefail
cd "$(dirname "$0")/.."
pg() { docker compose exec -T postgres "$@"; }
target=odakokur_restore_test
dump=$(mktemp)
cleanup() { rm -f "$dump"; pg dropdb -U odakokur --if-exists "$target"; }
trap cleanup EXIT
counts() {
  pg psql -U odakokur -d "$1" -Atc "SELECT table_name, (xpath('/row/c/text()', query_to_xml(format('SELECT count(*) AS c FROM %I', table_name), false, true, '')))[1] FROM information_schema.tables WHERE table_schema='public' ORDER BY 1"
}
pg pg_dump -U odakokur -Fc odakokur > "$dump"
pg dropdb -U odakokur --if-exists "$target"
pg createdb -U odakokur "$target"
pg pg_restore -U odakokur --exit-on-error -d "$target" < "$dump"
before=$(counts odakokur); after=$(counts "$target")
[ -n "$before" ] && [ "$before" = "$after" ] || { echo "Geri yükleme farklı"; diff <(echo "$before") <(echo "$after"); exit 1; }
echo "Yedek geri yüklendi, $(echo "$before" | wc -l | tr -d ' ') tablo eşit"
