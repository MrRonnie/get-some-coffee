# EventHive Database

This is a PostgreSQL database for an event booking platform. It stores users, the events they organize, and the bookings that attendees make. It answers practical questions such as which events have never been booked and how much each popular event has earned.

This project covers the database design (ERD) and four SQL reports.

---

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.
- A booking is the link between a user and an event. One user can attend many events, and one event can have many attendees, so `bookings` works as the table in the middle.
- Roles and booking statuses use `CHECK` constraints, so only the allowed values can be stored.
- Seat counts are protected by constraints: capacity must be above zero, and available seats must stay between zero and capacity.
- A booking keeps its own `total_price`, so a later change to an event's price does not change old bookings.
- Foreign keys have no `ON DELETE CASCADE`. An event or user that has bookings cannot be deleted by mistake, and the booking history is kept.
- Cancelled bookings stay in the table. Queries that report sales and revenue filter them out.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at`. A trigger refreshes `updated_at` whenever a row changes.

---

## Database Tables

### Users

Stores the people who use the platform.

- `id` (primary key, auto-generated)
- `name` (required)
- `email` (required, unique)
- `password` (required, stored hashed)
- `role` (`attendee` or `organizer`, default `attendee`)
- `created_at`, `updated_at`

### Events

Stores the events that organizers create.

- `id` (primary key, auto-generated)
- `title` (required, not unique, because two events can share a title)
- `description`, `category`, `date`, `location` (required)
- `total_seats` (above 0)
- `available_seats` (from 0 up to `total_seats`)
- `price` (0 or more, two decimal places)
- `organizer_id` (foreign key to `users`)
- `created_at`, `updated_at`

### Bookings

Stores every booking an attendee makes for an event.

- `id` (primary key, auto-generated)
- `event_id` (foreign key to `events`)
- `attendee_id` (foreign key to `users`)
- `tickets_booked` (above 0)
- `total_price` (0 or more, fixed at the time of booking)
- `status` (`confirmed` or `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

---

## Table Relationships

| Relationship                  | Forward | Reverse | Meaning                                                                                                                                                                     |
| ----------------------------- | :-----: | :-----: | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| User organizes events         |   1:N   |   N:1   | A user can organize zero or more events. Each event has one organizer.                                                                                                      |
| User makes bookings           |   1:N   |   N:1   | A user can make zero or more bookings. Each booking belongs to one user.                                                                                                    |
| Event receives bookings       |   1:N   |   N:1   | An event can have zero or more bookings. Each booking is for one event.                                                                                                     |
| Users and events (attendance) |   M:N   |   M:N   | A user can attend many events, and an event can have many attendees. The `bookings` table sits in the middle and holds the extra details such as tickets, price and status. |

---

## ERD

[EventHive ERD on drawSQL](https://drawsql.app/teams/mrronnie/diagrams/event-booking-table)

---

## queries.sql Explanation

All four queries are in `queries.sql`, in order, and each one is labelled with a comment.

### Query 1: Booking history (INNER JOIN)

Shows every booking with the attendee's name and the event's title, including cancelled ones, ordered by booking ID.
`bookings` is joined to `users` through `attendee_id` and to `events` through `event_id`, both with `INNER JOIN`. Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.

### Query 2: Events with no booking history (NOT EXISTS)

Finds events that have never received a booking.
For each event, the inner `SELECT` looks for any row in `bookings` that points to it. `NOT EXISTS` keeps the event only when nothing is found. An event with only cancelled bookings still has history, so it is not listed.

### Query 3: Available tech events (WHERE)

Lists `tech` events that still have a free seat and start on or after 1 February 2027, 09:00 (Dhaka time).
Three conditions are joined with `AND`. The date uses `>=`, so the exact cutoff time is included. The result is sorted by start time, then by event ID.

### Query 4: Ticket sales and revenue (GROUP BY and HAVING)

Reports events with more than two confirmed bookings, with their number of bookings, tickets sold and revenue.
`WHERE` removes cancelled bookings before grouping, because it filters rows. `GROUP BY` on the event ID and title makes one group per event, so two events with the same title stay separate. `HAVING COUNT(*) > 2` then removes small groups, because it filters groups after `COUNT` and `SUM` are calculated. The result is sorted by revenue (highest first), then by event ID.

---

## Key Features

- Three tables with primary keys, foreign keys and constraints
- Automatic `created_at` and `updated_at`, with a trigger for updates
- Booking totals fixed at booking time
- Use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT` and `SUM`
- Queries tested in PostgreSQL against the sample data (5 users, 7 events, 15 bookings)

---

## Viva Video

[VIVA VIDEO LINK ](https://drive.google.com/file/d/1qks-Ui0eV1d3vwrlWmEZx5zwi9GetayV/view?usp=sharing)

---

## Conclusion

EventHive shows how an event booking system can be modelled with three related tables, and how joins, existence checks, filters and grouped reports can answer real questions about its data.
