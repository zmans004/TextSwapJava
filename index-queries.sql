-- Query 1: Active listings for a specific ISBN
SELECT lid, seller_id, price, condition, posted_date
FROM LISTING
WHERE status = 'active' AND isbn = '9780262046305';

-- Query 2: Book search by title prefix
SELECT isbn, title, authors, edition
FROM BOOK
WHERE title LIKE 'Algorithms%';

-- Query 3: Wishlist summary (cheapest active listing price per wishlisted book)
SELECT w.isbn, MIN(l.price) AS cheapest_price
FROM WISHLIST w
JOIN LISTING l ON w.isbn = l.isbn
WHERE w.sid = 101 AND l.status = 'active'
GROUP BY w.isbn;

-- Query 4: Unmet demand (wishlisted books with no active listings)
SELECT b.isbn, b.title, COUNT(w.sid) AS wishlist_count
FROM BOOK b
JOIN WISHLIST w ON b.isbn = w.isbn
WHERE NOT EXISTS (
    SELECT 1 FROM LISTING l WHERE l.isbn = b.isbn AND l.status = 'active'
)
GROUP BY b.isbn, b.title;

-- Query 5: Sales statistics by book title
SELECT b.title, COUNT(p.lid) AS units_sold, COALESCE(SUM(l.price), 0) AS total_revenue
FROM BOOK b
LEFT JOIN LISTING l ON b.isbn = l.isbn
LEFT JOIN PURCHASE p ON l.lid = p.lid
GROUP BY b.title;

-- Query 6: Message thread for a listing
SELECT mid, sender_id, receiver_id, body, sent_date
FROM MESSAGE
WHERE lid = 101
ORDER BY sent_date;