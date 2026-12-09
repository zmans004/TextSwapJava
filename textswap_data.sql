-- TextSwap sample data
-- 12 students, 11 books, 25 listings, 12 purchases, 11 reviews,
-- 10 messages, 17 wishlist entries.

-- Student
INSERT INTO Student (sid, name, email, join_date) VALUES
(1,  'Maya Patel',      'maya.patel@campus.edu',      '2024-08-20'),
(2,  'Jordan Lee',      'jordan.lee@campus.edu',      '2024-08-22'),
(3,  'Sofia Ramirez',   'sofia.ramirez@campus.edu',   '2024-09-01'),
(4,  'Ethan Brooks',    'ethan.brooks@campus.edu',    '2024-09-05'),
(5,  'Aisha Khan',      'aisha.khan@campus.edu',      '2024-09-12'),
(6,  'Liam Nguyen',     'liam.nguyen@campus.edu',     '2024-09-15'),
(7,  'Priya Sharma',    'priya.sharma@campus.edu',    '2024-10-02'),
(8,  'Marcus Johnson',  'marcus.johnson@campus.edu',  '2024-10-10'),
(9,  'Chloe Kim',       'chloe.kim@campus.edu',       '2024-11-03'),
(10, 'Daniel Foster',   'daniel.foster@campus.edu',   '2024-11-18'),
(11, 'Hannah Wolf',     'hannah.wolf@campus.edu',     '2025-01-07'),
(12, 'Omar Hassan',     'omar.hassan@campus.edu',     '2025-01-14');

-- Book
INSERT INTO Book (isbn, title, authors, edition, publisher) VALUES
('9780262046305', 'Introduction to Algorithms',                    'Thomas H. Cormen, Charles E. Leiserson, Ronald L. Rivest, Clifford Stein', '4th',  'MIT Press'),
('9780078022159', 'Database System Concepts',                      'Abraham Silberschatz, Henry F. Korth, S. Sudarshan',                      '7th',  'McGraw-Hill'),
('9780133970777', 'Fundamentals of Database Systems',              'Ramez Elmasri, Shamkant B. Navathe',                                      '7th',  'Pearson'),
('9780134610993', 'Artificial Intelligence: A Modern Approach',    'Stuart Russell, Peter Norvig',                                            '4th',  'Pearson'),
('9781119800361', 'Operating System Concepts',                     'Abraham Silberschatz, Peter B. Galvin, Greg Gagne',                       '10th', 'Wiley'),
('9780135928615', 'Computer Networking: A Top-Down Approach',      'James F. Kurose, Keith W. Ross',                                          '8th',  'Pearson'),
('9781285741550', 'Calculus: Early Transcendentals',               'James Stewart',                                                           '8th',  'Cengage'),
('9780321982384', 'Linear Algebra and Its Applications',           'David C. Lay, Steven R. Lay, Judi J. McDonald',                           '5th',  'Pearson'),
('9781305585126', 'Principles of Economics',                       'N. Gregory Mankiw',                                                       '8th',  'Cengage'),
('9780135188743', 'Campbell Biology',                              'Lisa A. Urry, Michael L. Cain, Steven A. Wasserman, Peter V. Minorsky, Rebecca B. Orr', '12th', 'Pearson'),
('9780199270293', 'Organic Chemistry',                             'Jonathan Clayden, Nick Greeves, Stuart Warren',                           '2nd',  'Oxford University Press');

-- Listing
INSERT INTO Listing (lid, seller_id, isbn, price, condition, status, posted_date) VALUES
-- Will become sold: Maya (5 sales)
(1,  1,  '9780262046305', 55.00, 'good', 'active',    '2025-01-05'),
(2,  1,  '9780078022159', 48.00, 'good', 'active',    '2025-01-08'),
(3,  1,  '9780135928615', 42.00, 'fair', 'active',    '2025-01-30'),
(4,  1,  '9781119800361', 50.00, 'good', 'active',    '2025-02-12'),
(5,  1,  '9781285741550', 60.00, 'good', 'active',    '2025-02-28'),
-- Will become sold: Jordan (5 sales)
(6,  2,  '9780133970777', 45.00, 'fair', 'active',    '2025-01-12'),
(7,  2,  '9780134610993', 65.00, 'good', 'active',    '2025-01-28'),
(8,  2,  '9780321982384', 30.00, 'poor', 'active',    '2025-02-06'),
(9,  2,  '9781305585126', 38.00, 'fair', 'active',    '2025-02-25'),
(10, 2,  '9780135188743', 70.00, 'good', 'active',    '2025-03-01'),
-- Will become sold: Sofia (2 sales)
(11, 3,  '9780262046305', 58.00, 'good', 'active',    '2025-02-10'),
(12, 3,  '9780135188743', 75.00, 'good', 'active',    '2025-03-08'),
-- Cancelled
(13, 6,  '9780135188743', 72.00, 'good', 'cancelled', '2025-03-10'),
(25, 12, '9781305585126', 41.00, 'fair', 'cancelled', '2025-03-22'),
-- Active
(14, 3,  '9780262046305', 52.00, 'good', 'active',    '2025-04-02'),
(15, 1,  '9780262046305', 44.00, 'fair', 'active',    '2025-04-05'),
(16, 7,  '9780262046305', 35.00, 'poor', 'active',    '2025-04-07'),
(17, 2,  '9780078022159', 46.00, 'good', 'active',    '2025-04-08'),
(18, 4,  '9780133970777', 40.00, 'fair', 'active',    '2025-04-10'),
(19, 8,  '9780134610993', 60.00, 'good', 'active',    '2025-04-12'),
(20, 9,  '9781119800361', 45.00, 'fair', 'active',    '2025-04-14'),
(21, 3,  '9780135928615', 48.00, 'good', 'active',    '2025-04-15'),
(22, 10, '9781285741550', 55.00, 'good', 'active',    '2025-04-18'),
(23, 11, '9781285741550', 32.00, 'poor', 'active',    '2025-04-20'),
(24, 7,  '9780321982384', 34.00, 'good', 'active',    '2025-04-22');

-- Purchase  (price = listing price at time of sale)
INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date) VALUES
(1,  1,  4,  55.00, '2025-01-18'),
(2,  2,  5,  48.00, '2025-01-22'),
(3,  3,  6,  42.00, '2025-02-10'),
(4,  4,  7,  50.00, '2025-03-01'),
(5,  5,  8,  60.00, '2025-03-12'),
(6,  6,  1,  45.00, '2025-01-25'),
(7,  7,  9,  65.00, '2025-02-05'),
(8,  8,  10, 30.00, '2025-02-14'),
(9,  9,  11, 38.00, '2025-03-02'),
(10, 10, 12, 70.00, '2025-03-15'),
(11, 11, 2,  58.00, '2025-02-20'),
(12, 12, 4,  75.00, '2025-03-20');

-- Mark the purchased listings as sold. Harmless if a trigger
UPDATE Listing SET status = 'sold' WHERE lid BETWEEN 1 AND 12;

-- Review  (reviewer_id = buyer of the purchase; purchase 10 has no review)
-- Maya:   5,5,5,4,5 -> avg 4.8 with 5 sales  (passes)
-- Jordan: 4,3,4,5   -> avg 4.0 with 5 sales  (fails rating cutoff)
-- Sofia:  5,5       -> avg 5.0 with 2 sales  (fails sales cutoff)
INSERT INTO Review (rid, pid, reviewer_id, rating, comment) VALUES
(1,  1,  4,  5, 'Exactly as described, barely any highlighting.'),
(2,  2,  5,  5, 'Great condition and a quick meetup.'),
(3,  3,  6,  5, 'Cover is worn but the pages are clean, as listed.'),
(4,  4,  7,  4, 'Good copy, a few notes in the margins.'),
(5,  5,  8,  5, 'Perfect, saved me a lot of money.'),
(6,  6,  1,  4, 'Some water damage on a few pages, otherwise fine.'),
(7,  7,  9,  3, 'Condition was worse than described.'),
(8,  8,  10, 4, 'Poor condition as listed, fair price.'),
(9,  9,  11, 5, NULL),
(10, 11, 2,  5, 'Like new. Would buy again.'),
(11, 12, 4,  5, 'Seller was easy to deal with.');

-- Message  (sender and receiver are the buyer and seller of the listing)
-- Thread on listing 14: Hannah <-> Sofia 
INSERT INTO Message (mid, sender_id, receiver_id, lid, body, sent_date) VALUES
(1,  11, 3,  14, 'Hi, is the 4th edition still available?',          '2025-04-03 10:15:00'),
(2,  3,  11, 14, 'Yes, it is available. Minimal highlighting.',      '2025-04-03 11:02:00'),
(3,  11, 3,  14, 'Would you take $48?',                              '2025-04-03 11:30:00'),
(4,  3,  11, 14, 'I can do $50, no lower.',                          '2025-04-03 12:10:00'),
(5,  12, 8,  19, 'Does this include an online access code?',         '2025-04-13 09:00:00'),
(6,  8,  12, 19, 'No code, just the book.',                          '2025-04-13 09:45:00'),
(7,  4,  1,  1,  'Can we meet at the library tomorrow?',             '2025-01-16 14:20:00'),
(8,  1,  4,  1,  'Sure, 2 pm works.',                                '2025-01-16 14:35:00'),
(9,  10, 7,  24, 'Is this the 5th edition by Lay?',                  '2025-04-23 16:00:00'),
(10, 7,  10, 24, 'Yes, 5th edition.',                                '2025-04-23 17:10:00');

-- Wishlist
-- Campbell Biology (3), Principles of Economics (2) and Organic Chemistry (2)
-- have no active listings -> unmet demand
INSERT INTO Wishlist (sid, isbn, added_date) VALUES
(5,  '9780135188743', '2025-03-25'),
(7,  '9780135188743', '2025-03-28'),
(11, '9780135188743', '2025-04-01'),
(4,  '9780199270293', '2025-03-30'),
(6,  '9780199270293', '2025-04-02'),
(2,  '9781305585126', '2025-03-26'),
(8,  '9781305585126', '2025-04-03'),
(6,  '9780262046305', '2025-03-29'),
(9,  '9780262046305', '2025-04-04'),
(12, '9780262046305', '2025-04-06'),
(3,  '9781285741550', '2025-04-05'),
(5,  '9781285741550', '2025-04-09'),
(8,  '9780078022159', '2025-04-07'),
(12, '9780078022159', '2025-04-08'),
(1,  '9780134610993', '2025-04-10'),
(3,  '9780134610993', '2025-04-11'),
(2,  '9780135928615', '2025-04-12'),
(10, '9780133970777', '2025-04-13');

-- BR1  Duplicate email
-- INSERT INTO Student VALUES (13, 'Fake Maya', 'maya.patel@campus.edu', '2025-04-25');

-- BR3  Listing price must be > 0
-- INSERT INTO Listing VALUES (26, 4, '9780262046305', 0, 'good', 'active', '2025-04-25');

-- BR5  Invalid condition
-- INSERT INTO Listing VALUES (26, 4, '9780262046305', 20.00, 'excellent', 'active', '2025-04-25');

-- BR6  Invalid status
-- INSERT INTO Listing VALUES (26, 4, '9780262046305', 20.00, 'good', 'pending', '2025-04-25');

-- BR9  Listing for a book that does not exist (FK)
-- INSERT INTO Listing VALUES (26, 4, '0000000000000', 20.00, 'good', 'active', '2025-04-25');

-- BR9  Listing with no seller (NOT NULL)
-- INSERT INTO Listing VALUES (26, NULL, '9780262046305', 20.00, 'good', 'active', '2025-04-25');

-- BR2  Delete a student who has listings (ON DELETE RESTRICT)
-- DELETE FROM Student WHERE sid = 1;

-- BR4  Rating out of range
-- INSERT INTO Review VALUES (12, 10, 12, 6, 'Too high');

-- BR7  Listing sold twice (UNIQUE Purchase.lid)
-- INSERT INTO Purchase VALUES (13, 1, 5, 55.00, '2025-04-25');

-- BR8  Second review for the same purchase (UNIQUE Review.pid)
-- INSERT INTO Review VALUES (12, 1, 4, 5, 'Second review');

-- BR10 Buyer is the seller (listing 14 is Sofia's)
-- INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
-- SELECT 13, l.lid, 3, l.price, '2025-04-25'
-- FROM Listing l
-- WHERE l.lid = 14 AND l.status = 'active' AND l.seller_id <> 3;

-- BR11 Buying a cancelled listing (listing 25)
-- INSERT INTO Purchase (pid, lid, buyer_id, price, sale_date)
-- SELECT 13, l.lid, 2, l.price, '2025-04-25'
-- FROM Listing l
-- WHERE l.lid = 25 AND l.status = 'active' AND l.seller_id <> 2;

-- BR12 Review written by someone who is not the buyer (purchase 10 was Omar's)
-- INSERT INTO Review VALUES (12, 10, 2, 4, 'Not my purchase');

-- BR13 Message to yourself
-- INSERT INTO Message VALUES (11, 4, 4, 18, 'Talking to myself', '2025-04-25 10:00:00');

-- Wishlist duplicate (composite PK)
-- INSERT INTO Wishlist VALUES (5, '9780135188743', '2025-04-25');
