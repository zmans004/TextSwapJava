-- =====================================================================
-- TextSwap: test_queries.sql
-- Same queries as queries.sql with every ? replaced by a literal so the
-- file runs directly in psql. Run AFTER textswap_tables.sql and
-- textswap_data.sql:
--   cs166_psql -p 36667 -d postgres < ./test_queries.sql
-- All data-changing tests are wrapped in BEGIN ... ROLLBACK, so the
-- sample data is unchanged when the script finishes.
-- =====================================================================

\pset null '(null)'


\echo
\echo '===== Q1  Search: "algorithms", max $60, any condition ====='
SELECT l.lid, b.title, b.edition, b.isbn, l.price, l.condition,
       s.name AS seller, sr.avg_rating AS seller_rating,
       COALESCE(sr.num_reviews, 0) AS seller_reviews
FROM Listing l
JOIN Book    b ON b.isbn = l.isbn
JOIN Student s ON s.sid  = l.seller_id
LEFT JOIN (
        SELECT l2.seller_id, ROUND(AVG(r.rating), 2) AS avg_rating, COUNT(r.rid) AS num_reviews
        FROM Listing l2
        JOIN Purchase p ON p.lid = l2.lid
        JOIN Review   r ON r.pid = p.pid
        GROUP BY l2.seller_id
     ) sr ON sr.seller_id = l.seller_id
WHERE l.status = 'active'
  AND (b.title ILIKE '%algorithms%' OR b.authors ILIKE '%algorithms%' OR b.isbn = 'algorithms')
  AND l.price <= 60
  AND (CAST(NULL AS text) IS NULL OR l.condition = CAST(NULL AS text))
ORDER BY l.price ASC, sr.avg_rating DESC NULLS LAST;


\echo
\echo '===== Q1b Search: "database", max $50, condition = good ====='
SELECT l.lid, b.title, b.edition, b.isbn, l.price, l.condition,
       s.name AS seller, sr.avg_rating AS seller_rating,
       COALESCE(sr.num_reviews, 0) AS seller_reviews
FROM Listing l
JOIN Book    b ON b.isbn = l.isbn
JOIN Student s ON s.sid  = l.seller_id
LEFT JOIN (
        SELECT l2.seller_id, ROUND(AVG(r.rating), 2) AS avg_rating, COUNT(r.rid) AS num_reviews
        FROM Listing l2
        JOIN Purchase p ON p.lid = l2.lid
        JOIN Review   r ON r.pid = p.pid
        GROUP BY l2.seller_id
     ) sr ON sr.seller_id = l.seller_id
WHERE l.status = 'active'
  AND (b.title ILIKE '%database%' OR b.authors ILIKE '%database%' OR b.isbn = 'database')
  AND l.price <= 50
  AND (CAST('good' AS text) IS NULL OR l.condition = CAST('good' AS text))
ORDER BY l.price ASC, sr.avg_rating DESC NULLS LAST;


\echo
\echo '===== Q1c Search by author: "stewart", max $60, any condition ====='
SELECT l.lid, b.title, b.edition, b.isbn, l.price, l.condition,
       s.name AS seller, sr.avg_rating AS seller_rating,
       COALESCE(sr.num_reviews, 0) AS seller_reviews
FROM Listing l
JOIN Book    b ON b.isbn = l.isbn
JOIN Student s ON s.sid  = l.seller_id
LEFT JOIN (
        SELECT l2.seller_id, ROUND(AVG(r.rating), 2) AS avg_rating, COUNT(r.rid) AS num_reviews
        FROM Listing l2
        JOIN Purchase p ON p.lid = l2.lid
        JOIN Review   r ON r.pid = p.pid
        GROUP BY l2.seller_id
     ) sr ON sr.seller_id = l.seller_id
WHERE l.status = 'active'
  AND (b.title ILIKE '%stewart%' OR b.authors ILIKE '%stewart%' OR b.isbn = 'stewart')
  AND l.price <= 60
  AND (CAST(NULL AS text) IS NULL OR l.condition = CAST(NULL AS text))
ORDER BY l.price ASC, sr.avg_rating DESC NULLS LAST;


\echo
\echo '===== Q2  Wishlist summary for student 3 (Sofia) ====='
SELECT b.isbn, b.title, MIN(l.price) AS cheapest_price,
       COUNT(l.lid) AS active_copies,
       ROUND(AVG(sr.avg_rating), 2) AS avg_seller_rating
FROM Wishlist w
JOIN Book    b ON b.isbn = w.isbn
JOIN Listing l ON l.isbn = b.isbn AND l.status = 'active'
LEFT JOIN (
        SELECT l2.seller_id, AVG(r.rating) AS avg_rating
        FROM Listing l2
        JOIN Purchase p ON p.lid = l2.lid
        JOIN Review   r ON r.pid = p.pid
        GROUP BY l2.seller_id
     ) sr ON sr.seller_id = l.seller_id
WHERE w.sid = 3
GROUP BY b.isbn, b.title
ORDER BY cheapest_price ASC;


\echo
\echo '===== Q3  Unmet demand (NOT EXISTS) ====='
SELECT b.isbn, b.title, COUNT(*) AS wishlist_entries
FROM Wishlist w
JOIN Book b ON b.isbn = w.isbn
WHERE NOT EXISTS (
        SELECT 1 FROM Listing l
        WHERE l.isbn = b.isbn AND l.status = 'active'
      )
GROUP BY b.isbn, b.title
ORDER BY wishlist_entries DESC, b.title;


\echo
\echo '===== Q4  Sales statistics by title ====='
SELECT b.title, COUNT(*) AS total_sales, ROUND(AVG(p.price),2) AS avg_sale_price,
       MIN(p.price) AS lowest_sale, MAX(p.price) AS highest_sale
FROM Purchase p
JOIN Listing l ON l.lid  = p.lid
JOIN Book    b ON b.isbn = l.isbn
GROUP BY b.isbn, b.title
ORDER BY total_sales DESC, avg_sale_price DESC;


\echo
\echo '===== Q4b Sales statistics by author string ====='
SELECT b.authors, COUNT(*) AS total_sales, ROUND(AVG(p.price),2) AS avg_sale_price
FROM Purchase p
JOIN Listing l ON l.lid  = p.lid
JOIN Book    b ON b.isbn = l.isbn
GROUP BY b.authors
ORDER BY total_sales DESC;


\echo
\echo '===== Q5  Top sellers: rating > 4.5, at least 5 sales ====='
SELECT s.sid, s.name, COUNT(DISTINCT p.pid) AS completed_sales,
       COUNT(r.rid) AS reviews, ROUND(AVG(r.rating), 2) AS avg_rating,
       MAX(r.rating) AS best_review
FROM Student s
JOIN Listing  l ON l.seller_id = s.sid
JOIN Purchase p ON p.lid       = l.lid
LEFT JOIN Review r ON r.pid    = p.pid
GROUP BY s.sid, s.name
HAVING AVG(r.rating) > 4.5
   AND COUNT(DISTINCT p.pid) >= 5
ORDER BY avg_rating DESC, completed_sales DESC;


\echo
\echo '===== Q5b Same query with no cutoffs (shows why Jordan and Sofia fail) ====='
SELECT s.sid, s.name, COUNT(DISTINCT p.pid) AS completed_sales,
       COUNT(r.rid) AS reviews, ROUND(AVG(r.rating), 2) AS avg_rating,
       MAX(r.rating) AS best_review
FROM Student s
JOIN Listing  l ON l.seller_id = s.sid
JOIN Purchase p ON p.lid       = l.lid
LEFT JOIN Review r ON r.pid    = p.pid
GROUP BY s.sid, s.name
HAVING AVG(r.rating) > 0
   AND COUNT(DISTINCT p.pid) >= 1
ORDER BY avg_rating DESC, completed_sales DESC;


\echo
\echo '===== Q6  Demand versus supply ====='
SELECT b.isbn, b.title,
       COALESCE(w.cnt, 0) AS wishlist_entries,
       COALESCE(a.cnt, 0) AS active_listings,
       CASE WHEN COALESCE(a.cnt, 0) = 0 THEN NULL
            ELSE ROUND(COALESCE(w.cnt, 0)::numeric / a.cnt, 2)
       END AS demand_per_listing
FROM Book b
LEFT JOIN (SELECT isbn, COUNT(*) AS cnt FROM Wishlist GROUP BY isbn) w ON w.isbn = b.isbn
LEFT JOIN (SELECT isbn, COUNT(*) AS cnt FROM Listing WHERE status = 'active' GROUP BY isbn) a ON a.isbn = b.isbn
ORDER BY demand_per_listing DESC NULLS FIRST, wishlist_entries DESC;


\echo
\echo '===== Q7a Buy transaction, happy path: Hannah (11) buys listing 14 ====='
BEGIN;
SELECT lid, seller_id, price, status FROM Listing WHERE lid = 14 FOR UPDATE;

INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
SELECT (SELECT COALESCE(MAX(pid), 0) + 1 FROM Purchase),
       l.lid, 11, l.price, CURRENT_DATE
FROM Listing l
WHERE l.lid = 14 AND l.status = 'active' AND l.seller_id <> 11;

UPDATE Listing SET status = 'sold' WHERE lid = 14 AND status = 'active';

SELECT pid, lid, buyer_id, price, sale_date FROM Purchase WHERE lid = 14;
SELECT lid, status FROM Listing WHERE lid = 14;

\echo '--- second buyer (student 2) tries the same listing, now sold ---'
INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
SELECT (SELECT COALESCE(MAX(pid), 0) + 1 FROM Purchase),
       l.lid, 2, l.price, CURRENT_DATE
FROM Listing l
WHERE l.lid = 14 AND l.status = 'active' AND l.seller_id <> 2;
ROLLBACK;

\echo '--- after rollback: listing 14 should be active again, 12 purchases ---'
SELECT lid, status FROM Listing WHERE lid = 14;
SELECT COUNT(*) AS purchases FROM Purchase;


\echo
\echo '===== Q7b Buy transaction, business-rule failures (all should insert 0 rows) ====='
BEGIN;
\echo '--- Sofia (3) buys her own listing 14 ---'
INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
SELECT (SELECT COALESCE(MAX(pid), 0) + 1 FROM Purchase),
       l.lid, 3, l.price, CURRENT_DATE
FROM Listing l
WHERE l.lid = 14 AND l.status = 'active' AND l.seller_id <> 3;

\echo '--- student 2 buys cancelled listing 25 ---'
INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
SELECT (SELECT COALESCE(MAX(pid), 0) + 1 FROM Purchase),
       l.lid, 2, l.price, CURRENT_DATE
FROM Listing l
WHERE l.lid = 25 AND l.status = 'active' AND l.seller_id <> 2;

\echo '--- student 2 buys already-sold listing 1 ---'
INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
SELECT (SELECT COALESCE(MAX(pid), 0) + 1 FROM Purchase),
       l.lid, 2, l.price, CURRENT_DATE
FROM Listing l
WHERE l.lid = 1 AND l.status = 'active' AND l.seller_id <> 2;
ROLLBACK;


\echo
\echo '===== Q8  Message thread, listing 14, Hannah (11) <-> Sofia (3) ====='
SELECT m.mid, m.sent_date, s.name AS sender, m.body
FROM Message m
JOIN Student s ON s.sid = m.sender_id
WHERE m.lid = 14
  AND ( (m.sender_id = 11 AND m.receiver_id = 3)
     OR (m.sender_id = 3  AND m.receiver_id = 11) )
ORDER BY m.sent_date ASC;


\echo
\echo '===== Q9  Reprice and cancel ====='
BEGIN;
\echo '--- reprice listing 15 by its seller (1): expect UPDATE 1 ---'
UPDATE Listing SET price = 40.00 WHERE lid = 15 AND seller_id = 1 AND status = 'active';
\echo '--- reprice a sold listing (1): expect UPDATE 0 ---'
UPDATE Listing SET price = 40.00 WHERE lid = 1 AND seller_id = 1 AND status = 'active';
\echo '--- reprice listing 15 as the wrong seller (2): expect UPDATE 0 ---'
UPDATE Listing SET price = 40.00 WHERE lid = 15 AND seller_id = 2 AND status = 'active';
SELECT lid, price, status FROM Listing WHERE lid = 15;

\echo '--- cancel listing 16 by its seller (7): expect UPDATE 1 ---'
UPDATE Listing SET status = 'cancelled' WHERE lid = 16 AND seller_id = 7 AND status = 'active';
\echo '--- cancel listing 16 again: expect UPDATE 0 ---'
UPDATE Listing SET status = 'cancelled' WHERE lid = 16 AND seller_id = 7 AND status = 'active';
\echo '--- cancel sold listing 1: expect UPDATE 0 ---'
UPDATE Listing SET status = 'cancelled' WHERE lid = 1 AND seller_id = 1 AND status = 'active';
SELECT lid, price, status FROM Listing WHERE lid IN (1, 16) ORDER BY lid;
ROLLBACK;

\echo
\echo '===== Q9c Constraint check: reprice to $0 (expect an ERROR) ====='
BEGIN;
UPDATE Listing SET price = 0 WHERE lid = 15;
ROLLBACK;


\echo
\echo '===== Q10 Sellers with no review below 4 stars ====='
SELECT s.sid, s.name, COUNT(r.rid) AS reviews, ROUND(AVG(r.rating), 2) AS avg_rating
FROM Student s
JOIN Listing  l ON l.seller_id = s.sid
JOIN Purchase p ON p.lid       = l.lid
JOIN Review   r ON r.pid       = p.pid
WHERE NOT EXISTS (
        SELECT 1
        FROM Listing l2
        JOIN Purchase p2 ON p2.lid = l2.lid
        JOIN Review   r2 ON r2.pid = p2.pid
        WHERE l2.seller_id = s.sid
          AND r2.rating < 4
      )
GROUP BY s.sid, s.name
ORDER BY avg_rating DESC, reviews DESC;

\echo
\echo '===== done ====='