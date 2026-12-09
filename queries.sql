-- ---------------------------------------------------------------------
-- Q1  SEARCH ACTIVE LISTINGS                       [multi-table join]
-- Search by title, author, or ISBN with a max price and optional
-- condition filter, cheapest first. Shows the seller's rating.
-- Params: 1 '%'||term||'%'   (title)
--         2 '%'||term||'%'   (authors)
--         3 term             (exact ISBN)
--         4 max price        (e.g. 60)
--         5 condition        (NULL = any, or 'good' / 'fair' / 'poor')
--         6 condition        (same value as param 5)
-- Example: term = 'algorithms', max = 60, condition = NULL
-- ---------------------------------------------------------------------
SELECT l.lid,
       b.title,
       b.edition,
       b.isbn,
       l.price,
       l.condition,
       s.name                      AS seller,
       sr.avg_rating               AS seller_rating,
       COALESCE(sr.num_reviews, 0) AS seller_reviews
FROM Listing l
JOIN Book    b ON b.isbn = l.isbn
JOIN Student s ON s.sid  = l.seller_id
LEFT JOIN (
        -- seller rating = average of reviews on that seller's sold listings
        SELECT l2.seller_id,
               ROUND(AVG(r.rating), 2) AS avg_rating,
               COUNT(r.rid)            AS num_reviews
        FROM Listing  l2
        JOIN Purchase p ON p.lid = l2.lid
        JOIN Review   r ON r.pid = p.pid
        GROUP BY l2.seller_id
     ) sr ON sr.seller_id = l.seller_id
WHERE l.status = 'active'
  AND (b.title ILIKE ? OR b.authors ILIKE ? OR b.isbn = ?)
  AND l.price <= ?
  AND (CAST(? AS text) IS NULL OR l.condition = CAST(? AS text))
ORDER BY l.price ASC, sr.avg_rating DESC NULLS LAST;


-- ---------------------------------------------------------------------
-- Q2  WISHLIST SUMMARY FOR ONE STUDENT              [join + aggregate]
-- Every book the student wishlisted that has active listings, with the
-- cheapest asking price (MIN) and the average rating of the sellers
-- offering it. Books with no active listings do not appear (see Q3).
-- Params: 1 student id   (e.g. 3)
-- ---------------------------------------------------------------------
SELECT b.isbn,
       b.title,
       MIN(l.price)                  AS cheapest_price,
       COUNT(l.lid)                  AS active_copies,
       ROUND(AVG(sr.avg_rating), 2)  AS avg_seller_rating
FROM Wishlist w
JOIN Book    b ON b.isbn = w.isbn
JOIN Listing l ON l.isbn = b.isbn AND l.status = 'active'
LEFT JOIN (
        SELECT l2.seller_id, AVG(r.rating) AS avg_rating
        FROM Listing  l2
        JOIN Purchase p ON p.lid = l2.lid
        JOIN Review   r ON r.pid = p.pid
        GROUP BY l2.seller_id
     ) sr ON sr.seller_id = l.seller_id
WHERE w.sid = ?
GROUP BY b.isbn, b.title
ORDER BY cheapest_price ASC;


-- ---------------------------------------------------------------------
-- Q3  UNMET DEMAND                                     [NOT EXISTS]
-- Books that students want but that have zero active listings,
-- most-wanted first.
-- Params: none
-- Expected with sample data: Campbell Biology (3), Principles of
-- Economics (2), Organic Chemistry (2).
-- ---------------------------------------------------------------------
SELECT b.isbn,
       b.title,
       COUNT(*) AS wishlist_entries
FROM Wishlist w
JOIN Book b ON b.isbn = w.isbn
WHERE NOT EXISTS (
        SELECT 1
        FROM Listing l
        WHERE l.isbn = b.isbn
          AND l.status = 'active'
      )
GROUP BY b.isbn, b.title
ORDER BY wishlist_entries DESC, b.title;


-- ---------------------------------------------------------------------
-- Q4  SALES STATISTICS BY BOOK                              [aggregate]
-- Total sales, average / min / max sale price per book title.
-- Params: none
-- ---------------------------------------------------------------------
SELECT b.title,
       COUNT(*)              AS total_sales,
       ROUND(AVG(p.price),2) AS avg_sale_price,
       MIN(p.price)          AS lowest_sale,
       MAX(p.price)          AS highest_sale
FROM Purchase p
JOIN Listing l ON l.lid  = p.lid
JOIN Book    b ON b.isbn = l.isbn
GROUP BY b.isbn, b.title
ORDER BY total_sales DESC, avg_sale_price DESC;

-- Q4b  Same report grouped by author string instead of title
-- Params: none
SELECT b.authors,
       COUNT(*)              AS total_sales,
       ROUND(AVG(p.price),2) AS avg_sale_price
FROM Purchase p
JOIN Listing l ON l.lid  = p.lid
JOIN Book    b ON b.isbn = l.isbn
GROUP BY b.authors
ORDER BY total_sales DESC;


-- ---------------------------------------------------------------------
-- Q5  TOP SELLERS                              [HAVING + ranking]
-- Sellers with at least N completed sales and an average review rating
-- above R, ranked by rating. Sales count comes from purchases, so a
-- sale without a review still counts.
-- Params: 1 minimum rating (e.g. 4.5)
--         2 minimum sales  (e.g. 5)
-- Expected with sample data: Maya Patel (4.80, 5 sales).
-- Jordan fails the rating cutoff, Sofia fails the sales cutoff.
-- ---------------------------------------------------------------------
SELECT s.sid,
       s.name,
       COUNT(DISTINCT p.pid)       AS completed_sales,
       COUNT(r.rid)                AS reviews,
       ROUND(AVG(r.rating), 2)     AS avg_rating,
       MAX(r.rating)               AS best_review
FROM Student s
JOIN Listing  l ON l.seller_id = s.sid
JOIN Purchase p ON p.lid       = l.lid
LEFT JOIN Review r ON r.pid    = p.pid
GROUP BY s.sid, s.name
HAVING AVG(r.rating) > ?
   AND COUNT(DISTINCT p.pid) >= ?
ORDER BY avg_rating DESC, completed_sales DESC;


-- ---------------------------------------------------------------------
-- Q6  DEMAND VERSUS SUPPLY                         [join + aggregate]
-- For each book: wishlist entries, active listings, and the ratio.
-- A NULL ratio means zero active supply (shown first = most urgent).
-- Params: none
-- ---------------------------------------------------------------------
SELECT b.isbn,
       b.title,
       COALESCE(w.cnt, 0) AS wishlist_entries,
       COALESCE(a.cnt, 0) AS active_listings,
       CASE WHEN COALESCE(a.cnt, 0) = 0 THEN NULL
            ELSE ROUND(COALESCE(w.cnt, 0)::numeric / a.cnt, 2)
       END                AS demand_per_listing
FROM Book b
LEFT JOIN (SELECT isbn, COUNT(*) AS cnt
           FROM Wishlist
           GROUP BY isbn) w ON w.isbn = b.isbn
LEFT JOIN (SELECT isbn, COUNT(*) AS cnt
           FROM Listing
           WHERE status = 'active'
           GROUP BY isbn) a ON a.isbn = b.isbn
ORDER BY demand_per_listing DESC NULLS FIRST, wishlist_entries DESC;


-- ---------------------------------------------------------------------
-- Q7  BUY A LISTING                                    [TRANSACTION]
-- Run all steps on ONE connection with autoCommit = false.
-- If any step affects 0 rows or throws, call rollback().
-- Params (step 1): 1 listing id
--        (step 2): 1 buyer id, 2 listing id, 3 buyer id
--        (step 3): 1 listing id
-- ---------------------------------------------------------------------
-- Step 0 (Java): conn.setAutoCommit(false);

-- Step 1: lock the listing row so two buyers cannot race
SELECT lid, seller_id, price, status
FROM Listing
WHERE lid = ?
FOR UPDATE;

-- Step 2: record the purchase at the listing's current price.
-- Enforces: listing is active, buyer is not the seller.
-- executeUpdate() must return 1, otherwise rollback.
-- (If Purchase.pid is SERIAL/IDENTITY in your DDL, drop the pid
--  column and the subselect.)
INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
SELECT (SELECT COALESCE(MAX(pid), 0) + 1 FROM Purchase),
       l.lid, ?, l.price, CURRENT_DATE
FROM Listing l
WHERE l.lid = ?
  AND l.status = 'active'
  AND l.seller_id <> ?;

-- Step 3: mark the listing sold. executeUpdate() must return 1.
UPDATE Listing
SET status = 'sold'
WHERE lid = ?
  AND status = 'active';

-- Step 4 (Java): conn.commit();   on any failure: conn.rollback();
--                finally conn.setAutoCommit(true);


-- ---------------------------------------------------------------------
-- Q8  MESSAGE THREAD
-- All messages about one listing between two students, oldest first.
-- Params: 1 listing id
--         2 student A, 3 student B   (A -> B)
--         4 student B, 5 student A   (B -> A)
-- Example: listing 14, students 11 and 3 (Hannah <-> Sofia)
-- ---------------------------------------------------------------------
SELECT m.mid,
       m.sent_date,
       s.name AS sender,
       m.body
FROM Message m
JOIN Student s ON s.sid = m.sender_id
WHERE m.lid = ?
  AND ( (m.sender_id = ? AND m.receiver_id = ?)
     OR (m.sender_id = ? AND m.receiver_id = ?) )
ORDER BY m.sent_date ASC;


-- ---------------------------------------------------------------------
-- Q9  REPRICE OR CANCEL A LISTING                           [UPDATE]
-- Only the seller can change it, and only while it is still active.
-- executeUpdate() returning 0 means "not yours / not active / no such
-- listing"; show that message to the user.
-- ---------------------------------------------------------------------
-- Q9a Reprice. Params: 1 new price (> 0), 2 listing id, 3 seller id
UPDATE Listing
SET price = ?
WHERE lid = ?
  AND seller_id = ?
  AND status = 'active';

-- Q9b Cancel. Params: 1 listing id, 2 seller id
UPDATE Listing
SET status = 'cancelled'
WHERE lid = ?
  AND seller_id = ?
  AND status = 'active';