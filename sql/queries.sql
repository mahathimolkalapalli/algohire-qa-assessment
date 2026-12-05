-- Algohire Technologies QA Assessment - Part 5: SQL Data Verification
-- Database: PostgreSQL 19.0 (algohire_qa)

-- 1. REQUIRED QUERY 1: Find all rooms that are double-booked (overlapping dates)
SELECT b1.id AS booking_1, b2.id AS booking_2,
       r1.room_number, b1.room_id AS room_id_1, b2.room_id AS room_id_2,
       b1.checkin AS b1_in, b1.checkout AS b1_out,
       b2.checkin AS b2_in, b2.checkout AS b2_out
FROM bookings b1
JOIN bookings b2 ON b1.id < b2.id
JOIN rooms r1 ON b1.room_id = r1.id
JOIN rooms r2 ON b2.room_id = r2.id
WHERE LOWER(b1.status) = 'confirmed'
  AND LOWER(b2.status) = 'confirmed'
  AND (b1.room_id = b2.room_id OR r1.room_number = r2.room_number)
  AND b1.checkin < b2.checkout
  AND b1.checkout > b2.checkin;

-- 2. REQUIRED QUERY 2: Total captured revenue per room type (clean data only)
SELECT r.room_type,
       COUNT(DISTINCT b.id) AS valid_bookings,
       COALESCE(SUM(p.amount), 0) AS total_captured_revenue
FROM rooms r
LEFT JOIN bookings b ON r.id = b.room_id
  AND LOWER(b.status) = 'confirmed'
  AND b.checkout > b.checkin
LEFT JOIN payments p ON b.id = p.booking_id
  AND p.kind = 'charge'
  AND p.status = 'captured'
GROUP BY r.room_type
ORDER BY total_captured_revenue DESC;

-- 3. REQUIRED QUERY 3: Find orphan bookings, payments, and messages
SELECT 'Orphan Booking (Missing Room)' AS issue_type, b.id AS record_id, b.room_id AS missing_ref_id
FROM bookings b LEFT JOIN rooms r ON b.room_id = r.id WHERE r.id IS NULL
UNION ALL
SELECT 'Orphan Booking (Missing Guest)', b.id, b.guest_id
FROM bookings b LEFT JOIN guests g ON b.guest_id = g.id WHERE g.id IS NULL
UNION ALL
SELECT 'Orphan Payment (Missing Booking)', p.id, p.booking_id
FROM payments p LEFT JOIN bookings b ON p.booking_id = b.id WHERE b.id IS NULL
UNION ALL
SELECT 'Orphan Message (Missing Guest)', m.id, m.guest_id
FROM messages m LEFT JOIN guests g ON m.guest_id = g.id WHERE g.id IS NULL;

-- 4. REQUIRED QUERY 4: Find bookings where depositpaid contradicts payments
SELECT b.id AS booking_id, b.depositpaid, b.status AS booking_status,
       b.totalprice, p.id AS payment_id, p.amount AS paid_amount, p.status AS payment_status
FROM bookings b
LEFT JOIN payments p ON b.id = p.booking_id
WHERE (b.depositpaid = TRUE AND (p.id IS NULL OR p.status <> 'captured'))
   OR (b.depositpaid = FALSE AND p.status = 'captured');

-- 5A. Audit: Duplicate room numbers & invalid/NULL room prices
SELECT * FROM rooms
WHERE room_number IN (SELECT room_number FROM rooms GROUP BY room_number HAVING COUNT(*) > 1)
   OR price_per_night IS NULL OR price_per_night <= 0;

-- 5B. Audit: Duplicate guest accounts & invalid contact info
SELECT * FROM guests
WHERE LOWER(email) IN (SELECT LOWER(email) FROM guests GROUP BY LOWER(email) HAVING COUNT(*) > 1)
   OR email NOT LIKE '%@%.%' OR phone IS NULL;

-- 5C. Audit: Invalid booking date ranges, backdated creation, price mismatch, & status casing
SELECT b.id, b.room_id, b.checkin, b.checkout, (b.checkout - b.checkin) AS nights,
       b.totalprice, (r.price_per_night * (b.checkout - b.checkin)) AS expected_price,
       b.status, b.created_at
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
WHERE b.checkout <= b.checkin
   OR b.created_at::date > b.checkout
   OR b.status <> LOWER(b.status)
   OR b.totalprice <> (r.price_per_night * (b.checkout - b.checkin));

-- 5D. Audit: Duplicate payment charges, payments before booking, & captured charges on cancelled bookings
SELECT p.id AS payment_id, p.booking_id, p.amount, p.status AS payment_status,
       p.paid_at, b.status AS booking_status, b.created_at AS booking_created_at
FROM payments p
LEFT JOIN bookings b ON p.booking_id = b.id
WHERE p.paid_at < b.created_at
   OR (LOWER(b.status) = 'cancelled' AND p.status = 'captured')
   OR p.booking_id IN (
       SELECT booking_id FROM payments WHERE status = 'captured' GROUP BY booking_id, amount, paid_at HAVING COUNT(*) > 1
   );