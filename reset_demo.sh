#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

if [ -z "${MYSQL_PWD:-}" ]; then
    read -rsp "Password database: " MYSQL_PWD
    echo
fi
export MYSQL_PWD

JUMLAH="$(mysql "$@" -N db_kantinku -e "SELECT COUNT(*) FROM transaksi")"
read -rp "$JUMLAH transaksi akan dihapus permanen dan diganti 3 contoh. Menu dan akun tetap. Ketik reset untuk lanjut: " JAWAB
if [ "$JAWAB" != reset ]; then
    echo "Dibatalkan." >&2
    exit 1
fi

CACHE=""
if mysql "$@" -N -e "SELECT VERSION()" | grep -q TiDB; then
    CACHE=" AUTO_ID_CACHE 1"
fi

{
    echo "SET time_zone = '+07:00';"
    sed -n -e '/^DROP TABLE IF EXISTS transaksi/p' \
        -e '/^CREATE TABLE transaksi/,/;$/p' \
        -e '/^INSERT INTO transaksi/,/;$/p' db_kantinku.sql \
        | sed "/^CREATE TABLE transaksi (/,/^);/ s/^);/)$CACHE;/"
} | mysql "$@" db_kantinku

echo "Selesai. Laporan hari ini berisi 2 transaksi contoh."
