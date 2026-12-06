-- PART 5: SQL DATA VERIFICATION
-- Database: PostgreSQL
-- Reference date: 2026-03-01 00:00

-- ==========================================
-- SECTION 1: MANDATORY QUERIES
-- ==========================================

-- Q1: List every room with its confirmed booking count and total booked value.

SELECT
    r.id AS room_id,
    r.room_number,
    COUNT(b.id) AS confirmed_bookings,
    COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND b.status = 'confirmed'
GROUP BY r.id, r.room_number
ORDER BY r.id;

-- Q2: Identify guests who have made more than one booking.

SELECT
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    COUNT(b.id) AS total_bookings
FROM guests g
JOIN bookings b
    ON g.id = b.guest_id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;

-- Q3: Find rooms available for every night from March 12 to March 14 checkout.

SELECT
    r.id AS room_id,
    r.room_number,
    r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkout > b.checkin
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- Q4: Calculate confirmed booked nights per room within March 2026.

SELECT
    r.id AS room_id,
    r.room_number,
    COALESCE(
        SUM(
            LEAST(b.checkout, DATE '2026-04-01')
            - GREATEST(b.checkin, DATE '2026-03-01')
        ) FILTER (WHERE b.id IS NOT NULL),
        0
    ) AS nights_booked
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND LOWER(b.status) = 'confirmed'
    AND b.checkout > b.checkin
    AND b.checkin < DATE '2026-04-01'
    AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number
ORDER BY r.id;


-- ==========================================
-- SECTION 2: DATA AUDIT
-- ==========================================

-- DA-001: Identify duplicate room numbers.

SELECT room_number, COUNT(*) AS duplicate_count
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;

-- Possible cause: Room creation does not validate uniqueness.
-- Prevention: UNIQUE(room_number).

-- DA-002: Identify rooms with missing or non-positive prices.

SELECT id, room_number, price_per_night
FROM rooms
WHERE price_per_night IS NULL
   OR price_per_night <= 0;

-- Possible cause: Missing price validation during room creation.
-- Prevention: NOT NULL and CHECK(price_per_night > 0), assuming free rooms are not supported.

-- DA-003: Identify duplicate guest emails regardless of case.

SELECT LOWER(email) AS normalized_email,
       COUNT(*) AS duplicate_count
FROM guests
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;

-- Possible cause: Case-sensitive duplicate email validation.
-- Prevention: Unique index on LOWER(email), if email must uniquely identify a guest.

-- DA-004: Identify guests with missing phone numbers.

SELECT id, firstname, lastname, phone
FROM guests
WHERE phone IS NULL OR TRIM(phone) = '';

-- Possible cause: Missing mandatory contact-field validation.
-- Prevention: NOT NULL and a non-empty value check, if phone numbers are mandatory.

-- DA-005: Identify email addresses with invalid basic formatting.

SELECT id, firstname, lastname, email
FROM guests
WHERE email IS NULL
   OR email !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$';

-- Possible cause: Missing email format validation.
-- Prevention: Application-level email validation and a database format check.

-- DA-006: Identify bookings with reversed or identical dates.

SELECT id, room_id, checkin, checkout,
       checkout - checkin AS nights
FROM bookings
WHERE checkout <= checkin;

-- Possible cause: Missing booking date validation.
--Prevention: CHECK(checkout > checkin).

-- DA-007: Identify overlapping confirmed bookings for the same room.

SELECT
    b1.room_id,
    b1.id AS booking_1,
    b2.id AS booking_2,
    b1.checkin AS first_checkin,
    b1.checkout AS first_checkout,
    b2.checkin AS second_checkin,
    b2.checkout AS second_checkout
FROM bookings b1
JOIN bookings b2
    ON b1.room_id = b2.room_id
    AND b1.id < b2.id
WHERE LOWER(b1.status) = 'confirmed'
  AND LOWER(b2.status) = 'confirmed'
  AND b1.checkout > b1.checkin
  AND b2.checkout > b2.checkin
  AND b1.checkin < b2.checkout
  AND b1.checkout > b2.checkin;

-- Possible cause: Missing availability validation or concurrent booking requests.
-- Prevention: PostgreSQL exclusion constraint on room ID and booking date range.

-- DA-008: Identify bookings referencing nonexistent rooms.

SELECT b.id AS booking_id, b.room_id
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
WHERE r.id IS NULL;

-- Possible cause: Missing room existence validation or incorrect room deletion handling.
-- Prevention: Foreign key from bookings.room_id to rooms.id.

-- DA-009: Identify bookings referencing nonexistent guests.

SELECT b.id AS booking_id, b.guest_id
FROM bookings b
LEFT JOIN guests g ON b.guest_id = g.id
WHERE g.id IS NULL;

-- Possible cause: Booking creation without verifying guest existence.
-- Prevention: Foreign key from bookings.guest_id to guests.id.

-- DA-010: Identify non-standard booking status values.

SELECT id, status
FROM bookings
WHERE status IS NULL
   OR status NOT IN ('confirmed', 'cancelled');

-- Possible cause: Inconsistent status formatting.
-- Prevention: Standardised status values using an ENUM or CHECK constraint.

-- DA-011: Identify duplicate payment transactions.

SELECT booking_id, amount, kind, status, paid_at,
       COUNT(*) AS duplicate_count
FROM payments
GROUP BY booking_id, amount, kind, status, paid_at
HAVING COUNT(*) > 1;

--Possible cause: Repeated payment submission or missing idempotency handling.
--Prevention: Unique payment transaction reference or idempotency key.

-- DA-012: Identify bookings where captured charges exceed the booking value.

SELECT
    b.id AS booking_id,
    b.totalprice,
    SUM(p.amount) AS captured_amount,
    SUM(p.amount) - b.totalprice AS excess_amount
FROM bookings b
JOIN payments p ON b.id = p.booking_id
WHERE p.status = 'captured'
  AND p.kind = 'charge'
GROUP BY b.id, b.totalprice
HAVING SUM(p.amount) > b.totalprice;

--Possible cause: Duplicate charges or incorrect payment amount calculation.
--Prevention: Transactional validation preventing captured charges from exceeding the payable amount.

-- DA-013: Identify payments without an associated booking.

SELECT p.id AS payment_id, p.booking_id, p.amount
FROM payments p
LEFT JOIN bookings b ON p.booking_id = b.id
WHERE b.id IS NULL;

--Possible cause: Payment creation without booking validation or improper booking deletion.
--Prevention: Foreign key from payments.booking_id to bookings.id.

-- DA-014: Identify deposit-paid bookings without successful captured charges.

SELECT b.id AS booking_id, b.depositpaid
FROM bookings b
WHERE b.depositpaid = TRUE
AND NOT EXISTS (
    SELECT 1
    FROM payments p
    WHERE p.booking_id = b.id
      AND p.status = 'captured'
      AND p.kind = 'charge'
);

--Possible cause: Booking payment status updated before payment confirmation.
--Prevention: Update deposit status only after successful payment confirmation within a controlled transaction.

-- DA-015: Identify booking totals inconsistent with room price and number of nights.

SELECT
    b.id AS booking_id,
    r.price_per_night,
    b.checkout - b.checkin AS nights,
    b.totalprice AS actual_price,
    (b.checkout - b.checkin) * r.price_per_night
        AS expected_price
FROM bookings b
JOIN rooms r ON b.room_id = r.id
WHERE b.checkout > b.checkin
  AND r.price_per_night > 0
  AND b.totalprice <>
      (b.checkout - b.checkin) * r.price_per_night;

--Possible cause: Incorrect price calculation or an undocumented additional charge.
--Prevention: Server-side price calculation using the agreed nightly rate stored at booking creation.


-- DA-016: Identify messages associated with nonexistent guests.

SELECT m.id AS message_id, m.guest_id, m.subject
FROM messages m
LEFT JOIN guests g ON m.guest_id = g.id
WHERE g.id IS NULL;

--Possible cause: Missing guest validation or improper guest deletion.
--Prevention: Foreign key from messages.guest_id to guests.id, if messages require an existing guest.

-- DA-017: Identify bookings created after check-in
-- and payments recorded before booking creation.

SELECT
    'Booking created after check-in' AS issue,
    id AS record_id,
    created_at AS recorded_time,
    checkin::timestamp AS reference_time
FROM bookings
WHERE created_at::date > checkin

UNION ALL

SELECT
    'Payment before booking creation',
    p.id,
    p.paid_at,
    b.created_at
FROM payments p
JOIN bookings b ON p.booking_id = b.id
WHERE p.paid_at < b.created_at;

--Possible cause: Missing chronological validation, delayed record creation or incorrect timestamp assignment.
--Prevention: Chronological validation and consistent timestamp handling. Cross-table timestamp validation may require a trigger or application-level transaction check.