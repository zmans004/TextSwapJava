DROP INDEX IF EXISTS idx_listing_isbn;
DROP INDEX IF EXISTS idx_listing_status;
DROP INDEX IF EXISTS idx_book_title;
DROP INDEX IF EXISTS idx_wishlist_isbn;
DROP INDEX IF EXISTS idx_purchase_buyer_id;
DROP INDEX IF EXISTS idx_message_lid;

-- Speed up filtering and joining listings by book ISBN
CREATE INDEX idx_listing_isbn ON LISTING(isbn);

-- Speed up filtering active/sold/cancelled listings
CREATE INDEX idx_listing_status ON LISTING(status);

-- Speed up book searches and prefix filters by title
CREATE INDEX idx_book_title ON BOOK(title);

-- Speed up wishlist lookups and unmet-demand joins by ISBN
CREATE INDEX idx_wishlist_isbn ON WISHLIST(isbn);

-- Speed up buyer purchase history and rating joins
CREATE INDEX idx_purchase_buyer_id ON PURCHASE(buyer_id);

-- Speed up listing message thread lookups
CREATE INDEX idx_message_lid ON MESSAGE(lid);