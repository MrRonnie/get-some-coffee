-- Query 1
SELECT
  bookings.id AS booking_id,
  users.name AS attendee_name,
  events.id AS event_id,
  events.title AS event_title,
  bookings.tickets_booked,
  bookings.total_price,
  bookings.status
FROM
  bookings
  INNER JOIN users ON bookings.attendee_id = users.id
  INNER JOIN events ON bookings.event_id = events.id
ORDER BY
  bookings.id ASC;


-- Query 2
SELECT
  events.id AS event_id,
  events.title,
  events.category
FROM
  events
WHERE
  NOT EXISTS (
    SELECT
      1
    FROM
      bookings
    WHERE
      bookings.event_id = events.id
  )
ORDER BY
  events.id ASC;


-- Query 3
SELECT
  events.id AS event_id,
  events.title,
  events.available_seats,
  events.price
FROM
  events
WHERE
  events.category = 'tech'
  AND events.available_seats > 0
  AND events.date >= '2027-02-01 09:00:00+06'
ORDER BY
  events.date ASC,
  events.id ASC;


-- Query 4
SELECT
  events.id AS event_id,
  events.title,
  COUNT(*) AS confirmed_bookings,
  SUM(bookings.tickets_booked) AS tickets_sold,
  SUM(bookings.total_price) AS revenue
FROM
  events
  INNER JOIN bookings ON bookings.event_id = events.id
WHERE
  bookings.status = 'confirmed'
GROUP BY
  events.id,
  events.title
HAVING
  COUNT(*) > 2
ORDER BY
  revenue DESC,
  events.id ASC;