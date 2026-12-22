#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

if [ -z "${MYSQL_PWD:-}" ]; then
    read -rsp "Password database: " MYSQL_PWD
    echo
fi
export MYSQL_PWD

ADA="$(mysql "$@" -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'db_kantinku'")"
if [ "$ADA" != 0 ]; then
    echo "db_kantinku sudah berisi tabel, dibatalkan supaya data tidak terhapus." >&2
    exit 1
fi

ADMIN="$(openssl rand -hex 8)"
KASIR="$(openssl rand -hex 8)"
hash() { printf '%s' "$1" | shasum -a 256 | cut -d' ' -f1; }

sed -e "s/$(hash admin123)/$(hash "$ADMIN")/" \
    -e "s/$(hash kasir123)/$(hash "$KASIR")/" \
    -e '/^CREATE TABLE transaksi (/,/^);/ s/^);/) AUTO_ID_CACHE 1;/' \
    db_kantinku.sql | mysql "$@"

echo "admin / $ADMIN"
echo "kasir / $KASIR"
