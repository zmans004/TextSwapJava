#!/bin/bash
DB="zmans004_DB"
PORT="${PGPORT:-36667}"
PSQL="psql -h 127.0.0.1 -p $PORT -d $DB"

$PSQL -c "DROP INDEX IF EXISTS idx_listing_isbn, idx_listing_status, idx_book_title, idx_wishlist_isbn, idx_purchase_buyer_id, idx_message_lid;" > /dev/null 2>&1

echo "Query time without indexes"
cat <(echo '\timing on') <(echo '\o /dev/null') index-queries.sql | $PSQL 2>&1 | grep "Time:" | awk '{i++; print "Query" i ": " $(NF-1) " " $NF}'

$PSQL -f create-indexes.sql > /dev/null 2>&1

echo "Query time with indexes"
cat <(echo '\timing on') <(echo '\o /dev/null') index-queries.sql | $PSQL 2>&1 | grep "Time:" | awk '{i++; print "Query" i ": " $(NF-1) " " $NF}'