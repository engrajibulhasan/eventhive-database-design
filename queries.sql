-- EventHive Event Booking · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings


-- Query 1
-- Booking history: every booking with the attendee's name and the event's title.
-- INNER JOIN across all three tables, cancelled bookings included, lowest booking ID first.
SELECT
  bk.id AS booking_id,
  u.name AS attendee_name,
  e.id AS event_id,
  e.title AS event_title,
  bk.tickets_booked AS tickets_booked,
  bk.total_price AS total_price,
  bk.status AS status
FROM
  bookings AS bk
  INNER JOIN users AS u ON u.id = bk.attendee_id
  INNER JOIN events AS e ON e.id = bk.event_id
ORDER BY
  bk.id ASC;


-- Query 2
-- Events with no booking history: events that have never received a booking.
-- NOT EXISTS, so an event with only cancelled bookings still counts as booked.
SELECT
  e.id AS event_id,
  e.title AS title,
  e.category AS category
FROM
  events AS e
WHERE
  NOT EXISTS (
    SELECT
      1
    FROM
      bookings AS bk
    WHERE
      bk.event_id = e.id
  )
ORDER BY
  e.id ASC;



-- Query 3
-- Available tech events: tech events with a free seat starting on or after 2027-02-01 09:00:00+06.
-- WHERE and AND filter the rows, earliest start time first, ties broken by event ID.
SELECT
  e.id AS event_id,
  e.title AS title,
  e.available_seats AS available_seats,
  e.price AS price
FROM
  events AS e
WHERE
  e.category = 'tech'
  AND e.available_seats > 0
  AND e.date >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY
  e.date ASC,
  e.id ASC;



-- Query 4
-- Ticket sales and revenue: events with more than two confirmed bookings.
-- WHERE keeps confirmed bookings, GROUP BY event ID, HAVING COUNT > 2, highest revenue first.
SELECT
  e.id AS event_id,
  e.title AS title,
  COUNT(bk.id) AS confirmed_bookings,
  SUM(bk.tickets_booked) AS tickets_sold,
  SUM(bk.total_price) AS revenue
FROM
  events AS e
  INNER JOIN bookings AS bk ON bk.event_id = e.id
WHERE
  bk.status = 'confirmed'
GROUP BY
  e.id,
  e.title
HAVING
  COUNT(bk.id) > 2
ORDER BY
  revenue DESC,
  e.id ASC;