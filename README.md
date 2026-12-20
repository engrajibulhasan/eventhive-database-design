# EventHive Event Booking System

## Project Overview

EventHive is a small PostgreSQL project for an event booking platform. Organizers post events, people book tickets, and the database keeps track of seats and money.

I built it to answer a few questions an organizer would actually ask: Which events has nobody booked yet? Which tech events still have seats? How much has each popular event earned?

---

## Design Considerations

A few things shaped the design:

- There are only three tables: users, events and bookings.
- A user can book the same event more than once, so there's no "one booking per user" rule.
- One booking can be for several tickets. When it's confirmed, that many seats are taken from the event. If there aren't enough seats, the booking is rejected.
- Cancelling doesn't delete the booking. The seats go back to the event, but the record stays so we still have the history. Cancelled bookings just don't count toward sales or revenue.
- The booking saves its own total price. If the organizer changes the ticket price later, old bookings keep the price people actually paid.
- Organizers can book tickets too, just not for their own events.
- I used CHECK constraints for role and status instead of ENUM types. They're simpler and easier to change.
- Available seats can never go below zero or above the total seats.
- Passwords are stored hashed.
- Every table has `created_at` and `updated_at`, filled in automatically.

---

## Database Tables

### Users Table

Everyone with an account, both attendees and organizers.

- id (primary key, auto-generated)
- name
- email (unique)
- password (hashed)
- role (attendee or organizer, attendee by default)
- created_at, updated_at

---

### Events Table

The events organizers create.

- id (primary key, auto-generated)
- title (not unique, two events can have the same name)
- description
- category
- date (date and time)
- location
- total_seats (more than 0)
- available_seats (between 0 and total_seats, starts full)
- price (can be 0 for free events, never negative)
- organizer_id (foreign key to users)
- created_at, updated_at

---

### Bookings Table

Each time someone books tickets. This is the table that connects users and events.

- id (primary key, auto-generated)
- event_id (foreign key to events)
- attendee_id (foreign key to users)
- tickets_booked (at least 1)
- total_price (tickets × price at the time of booking)
- status (confirmed or cancelled, confirmed by default)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
| --- | :---: | :---: | --- |
| User (organizer) → Events | 1:N | N:1 | An organizer can run many events. Each event has one organizer. |
| User → Bookings | 1:N | N:1 | A user can make many bookings. Each booking is made by one user. |
| Event → Bookings | 1:N | N:1 | An event can get many bookings, or none. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | Users and events are many-to-many through bookings. The bookings table holds the details like tickets, price and status. |

---

## ERD

[EventHive ERD](https://drawsql.app/teams/md-rajibul/diagrams/evenhive)

---

## queries.sql Explanation

All four queries are in queries.sql, in order, each with a comment on top.

---

### Query 1: INNER JOIN

Requirement:  
Show every booking with who booked it and which event it's for, including cancelled ones, sorted by booking ID.

Explanation:  
I join bookings to users (on attendee_id) and to events (on event_id). INNER JOIN is fine here because every booking must have a real user and event. The foreign keys make sure of that. I don't filter on status, so cancelled bookings show up too.

---

### Query 2: NOT EXISTS

Requirement:  
Find events that have never been booked.

Explanation:  
For each event, the subquery checks if there's any booking for it. NOT EXISTS keeps the event only if there isn't one. I don't check the status, because an event whose bookings were all cancelled was still booked at some point. Event 106 is a good example.

---

### Query 3: WHERE

Requirement:  
List tech events that still have seats and start on or after 1 February 2027, 9:00 AM Dhaka time.

Explanation:  
Three conditions with AND: category is tech, available_seats is more than 0, and the date is `>= '2027-02-01 09:00:00+06'`. I used `>=` so an event starting exactly at 9:00 is included. The date is fixed, so the result is the same whenever you run it. Sorted by start time, then event ID.

---

### Query 4: GROUP BY and HAVING

Requirement:  
For events with more than two confirmed bookings, show the number of confirmed bookings, tickets sold and revenue.

Explanation:  
WHERE drops the cancelled bookings first. Then GROUP BY puts the rest into one group per event. I group by event ID and not title, because there are two different "SQL Bootcamp" events. HAVING keeps only events with more than 2 bookings. It has to be HAVING and not WHERE, because the count only exists after grouping. Revenue adds up each booking's saved total_price, so bookings made before a price change still count at their old price. Highest revenue comes first, and when two events tie, the smaller ID comes first.

---

## Key Features

- Simple three-table design with keys and constraints
- Booking keeps the price from when it was made
- Cancelled bookings stay in history but don't count as sales
- Uses INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Tested in PostgreSQL with sample data

---

## Viva Video

- Viva Video 1 · Primary Keys: [Watch on Google Drive](https://drive.google.com/file/d/1M_awwmfJJXSZtRts0iWOWTYJYwd1ESEO/view?usp=drivesdk)
- Viva Video 2 · Foreign Keys: [Watch on Google Drive](https://drive.google.com/file/d/1SEaqzO3-rsZmE7lkcVCAQlgF6nCMITRU/view?usp=drivesdk)
- Viva Video 3 · Filtering (WHERE vs HAVING): [Watch on Google Drive](https://drive.google.com/file/d/18atw8rdLKPXfDM9SB_r_fO_4CQm8ftXX/view?usp=drivesdk)
- Viva Video 4 · Joins (INNER JOIN vs LEFT JOIN): [Watch on Google Drive](https://drive.google.com/file/d/1UnRVxvWOPYXQlRrdYeMSOobGcCIzq7GC/view?usp=drivesdk)

---

## Conclusion

That's EventHive: three tables, a few rules to keep seats and prices correct, and four queries that cover joins, existence checks, filtering and grouping.
