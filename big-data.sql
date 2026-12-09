-- Drop existing custom indexes for the "before" benchmark
DROP INDEX IF EXISTS idx_listing_isbn;
DROP INDEX IF EXISTS idx_listing_status;
DROP INDEX IF EXISTS idx_book_title;

-- Add extra books (starting after the 11 sample books)
INSERT INTO BOOK (isbn, title, authors, edition, publisher)
SELECT
   LPAD((9781000000000 + g)::text, 13, '0'),
   CASE WHEN g % 10 = 0 THEN 'Algorithms Benchmark ' || g
        ELSE 'Textbook Topic ' || g END,
   'Author ' || (g % 250),
   ((g % 8) + 1)::text || 'th',
   'Publisher ' || (g % 20)
FROM generate_series(1, 2000) AS g
ON CONFLICT (isbn) DO NOTHING;

-- Add extra students (starting after sid 12)
INSERT INTO STUDENT (sid, name, email, join_date)
SELECT
   100 + g,
   'Student ' || g,
   'student' || g || '@campus.edu',
   DATE '2024-08-01' + (g % 200)
FROM generate_series(1, 500) AS g
ON CONFLICT (sid) DO NOTHING;

-- Add 20,000 listings (starting after lid 25)
INSERT INTO LISTING (lid, seller_id, isbn, price, condition, status, posted_date)
SELECT
   100 + g,
   101 + (g % 500),
   CASE WHEN g % 25 = 0 THEN '9780262046305'
        ELSE LPAD((9781000000000 + 1 + (g % 2000))::text, 13, '0') END,
   ROUND((15 + (g % 85) + ((g % 99) / 100.0))::numeric, 2),
   (ARRAY['good', 'fair', 'poor'])[1 + (g % 3)],
   CASE WHEN g % 4 = 0 THEN 'active'
        WHEN g % 4 = 1 THEN 'sold'
        ELSE 'cancelled' END,
   DATE '2025-01-01' + (g % 120)
FROM generate_series(1, 20000) AS g
ON CONFLICT (lid) DO NOTHING;

-- Add 10,000 wishlist entries
INSERT INTO WISHLIST (sid, isbn, added_date)
SELECT
   101 + (g % 500),
   LPAD((9781000000000 + 1 + (g % 2000))::text, 13, '0'),
   DATE '2025-01-10' + (g % 100)
FROM generate_series(1, 10000) AS g
ON CONFLICT (sid, isbn) DO NOTHING;

-- BEFORE 1: Active listings for a specific ISBN
EXPLAIN ANALYZE
SELECT lid, seller_id, price, condition, posted_date
FROM LISTING
WHERE status = 'active' AND isbn = '9780262046305';

-- BEFORE 2: Book prefix search by title
EXPLAIN ANALYZE
SELECT isbn, title, authors, edition
FROM BOOK
WHERE title LIKE 'Algorithms%';