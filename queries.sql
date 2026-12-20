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