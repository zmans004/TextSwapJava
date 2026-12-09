DROP TABLE IF EXISTS WISHLIST CASCADE;
DROP TABLE IF EXISTS MESSAGE CASCADE;
DROP TABLE IF EXISTS REVIEW CASCADE;
DROP TABLE IF EXISTS PURCHASE CASCADE;
DROP TABLE IF EXISTS LISTING CASCADE;
DROP TABLE IF EXISTS BOOK CASCADE;
DROP TABLE IF EXISTS STUDENT CASCADE;

CREATE TABLE STUDENT (
    sid int,
    name text NOT NULL,
    email text NOT NULL UNIQUE,
    join_date date NOT NULL,
    primary key (sid)
);

CREATE TABLE BOOK (
    isbn text,
    title text NOT NULL,
    authors text,
    edition text,
    publisher text,
    primary key (isbn)
);

CREATE TABLE LISTING (
    lid int,
    seller_id int NOT NULL,
    isbn text NOT NULL,
    price numeric(8,2) NOT NULL CHECK (price > 0),
    condition text NOT NULL CHECK (condition IN ('good', 'fair', 'poor')),
    status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'sold', 'cancelled')),
    posted_date date NOT NULL,
    primary key (lid),
    foreign key (seller_id) references STUDENT(sid),
    foreign key (isbn) references BOOK(isbn)
);

CREATE TABLE PURCHASE (
    pid int,
    lid int NOT NULL UNIQUE,
    buyer_id int NOT NULL,
    price numeric(8,2) NOT NULL CHECK (price > 0),
    sale_date date NOT NULL,
    primary key (pid),
    UNIQUE (pid, buyer_id),
    foreign key (lid) references LISTING(lid),
    foreign key (buyer_id) references STUDENT(sid)
);

CREATE TABLE REVIEW (
    rid int,
    pid int NOT NULL UNIQUE,
    reviewer_id int NOT NULL,
    rating int NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment text,
    primary key (rid),
    foreign key (reviewer_id) references STUDENT(sid),
    -- only the buyer can review: (pid, reviewer_id) must match a purchase's (pid, buyer_id)
    foreign key (pid, reviewer_id) references PURCHASE(pid, buyer_id)
);

CREATE TABLE MESSAGE (
    mid int,
    sender_id int NOT NULL,
    receiver_id int NOT NULL,
    lid int NOT NULL,
    body text NOT NULL,
    sent_date timestamp NOT NULL,
    primary key (mid),
    foreign key (sender_id) references STUDENT(sid),
    foreign key (receiver_id) references STUDENT(sid),
    foreign key (lid) references LISTING(lid),
    CHECK (sender_id <> receiver_id)
);

CREATE TABLE WISHLIST (
    sid int,
    isbn text,
    added_date date NOT NULL,
    primary key (sid, isbn),
    foreign key (sid) references STUDENT(sid) on delete cascade,
    foreign key (isbn) references BOOK(isbn) on delete cascade
);

-- Indexes
CREATE INDEX idx_listing_isbn ON LISTING(isbn);
CREATE INDEX idx_listing_status ON LISTING(status);
CREATE INDEX idx_book_title ON BOOK(title);
