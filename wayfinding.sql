-- Way Finding | MAC 250 Custom Application Database Architecture
-- Run once in a fresh MySQL schema. All riders and alerts are fictional.
CREATE DATABASE IF NOT EXISTS wayfinding;
USE wayfinding;

-- Phase 2: Table definitions
CREATE TABLE riders (
    rider_id INT NOT NULL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE routes (
    route_id INT NOT NULL PRIMARY KEY,
    route_code VARCHAR(15) NOT NULL,
    transit_mode VARCHAR(10) NOT NULL,
    route_name VARCHAR(100) NOT NULL,
    UNIQUE (transit_mode, route_code)
);

CREATE TABLE saved_routes (
    rider_id INT NOT NULL,
    route_id INT NOT NULL,
    PRIMARY KEY (rider_id, route_id),
    FOREIGN KEY (rider_id) REFERENCES riders (rider_id),
    FOREIGN KEY (route_id) REFERENCES routes (route_id)
);

CREATE TABLE commute_reminders (
    reminder_id INT NOT NULL PRIMARY KEY,
    rider_id INT NOT NULL,
    route_id INT NOT NULL,
    weekday_number INT NOT NULL,
    reminder_time TIME NOT NULL,
    UNIQUE (rider_id, route_id, weekday_number, reminder_time),
    FOREIGN KEY (rider_id, route_id) REFERENCES saved_routes (rider_id, route_id),
    CHECK (weekday_number BETWEEN 1 AND 7),
    CHECK (reminder_time BETWEEN '00:00:00' AND '23:59:59')
);

CREATE TABLE service_alerts (
    alert_id INT NOT NULL PRIMARY KEY,
    route_id INT NOT NULL,
    alert_message VARCHAR(250) NOT NULL,
    starts_at TIMESTAMP NOT NULL,
    ends_at TIMESTAMP NULL DEFAULT NULL,
    FOREIGN KEY (route_id) REFERENCES routes (route_id),
    CHECK (ends_at IS NULL OR ends_at > starts_at)
);

-- Phase 3: Five sample rows per table
INSERT INTO riders (rider_id, full_name, email) VALUES
    (1, 'Maya Chen', 'maya@example.com'),
    (2, 'Jordan Lee', 'jordan@example.com'),
    (3, 'Sam Rivera', 'sam@example.com'),
    (4, 'Alex Patel', 'alex@example.com'),
    (5, 'Jamie Brooks', 'jamie@example.com');

INSERT INTO routes (route_id, route_code, transit_mode, route_name) VALUES
    (1, '7', 'Subway', 'Flushing Local'),
    (2, 'E', 'Subway', 'Eighth Avenue Local'),
    (3, 'G', 'Subway', 'Brooklyn-Queens Crosstown'),
    (4, 'Q32', 'Bus', 'Jackson Heights to Midtown'),
    (5, 'B62', 'Bus', 'Long Island City to Downtown Brooklyn');

INSERT INTO saved_routes (rider_id, route_id) VALUES
    (1, 1), (1, 4), (2, 1), (3, 2), (4, 3);

-- Monday is 1, Sunday is 7. Reminder times are New York local time.
INSERT INTO commute_reminders
    (reminder_id, rider_id, route_id, weekday_number, reminder_time)
VALUES
    (1, 1, 1, 1, '07:30:00'),
    (2, 2, 1, 1, '08:15:00'),
    (3, 3, 2, 1, '07:45:00'),
    (4, 1, 4, 3, '08:00:00'),
    (5, 4, 3, 5, '09:00:00');

INSERT INTO service_alerts (alert_id, route_id, alert_message, starts_at, ends_at) VALUES
    (1, 1, 'Delays due to signal maintenance', '2026-12-14 08:00:00', '2026-12-14 10:00:00'),
    (2, 2, 'Delays due to a track inspection', '2026-12-14 06:30:00', '2026-12-14 07:30:00'),
    (3, 3, 'Delays due to equipment repairs', '2026-12-14 11:00:00', NULL),
    (4, 4, 'Detour due to road work', '2026-12-14 08:15:00', NULL),
    (5, 5, 'Temporary stop relocation', '2026-12-14 08:00:00', '2026-12-14 15:00:00');

-- Query 1: Rank routes by saves, including routes with zero saves.
SELECT r.route_code, r.transit_mode, r.route_name,
       COUNT(s.rider_id) AS rider_saves
FROM routes AS r
LEFT JOIN saved_routes AS s ON s.route_id = r.route_id
GROUP BY r.route_id, r.route_code, r.transit_mode, r.route_name
ORDER BY rider_saves DESC, r.route_code, r.transit_mode;

-- Query 2: Find saved-route riders affected at a fixed demo time.
-- An alert is active from its start up to, but excluding, its end.
SELECT u.full_name, r.route_code, r.transit_mode, a.alert_message, a.ends_at
FROM service_alerts AS a
JOIN routes AS r ON r.route_id = a.route_id
JOIN saved_routes AS s ON s.route_id = r.route_id
JOIN riders AS u ON u.rider_id = s.rider_id
WHERE a.starts_at <= '2026-12-14 08:30:00'
  AND (a.ends_at IS NULL OR a.ends_at > '2026-12-14 08:30:00')
ORDER BY r.route_code, r.transit_mode, u.full_name, a.alert_id;

-- Query 3: Compare Monday reminder demand.
SELECT r.route_code, r.transit_mode,
       COUNT(*) AS reminder_count,
       COUNT(DISTINCT m.rider_id) AS distinct_riders,
       MIN(m.reminder_time) AS earliest_reminder
FROM commute_reminders AS m
JOIN routes AS r ON r.route_id = m.route_id
WHERE m.weekday_number = 1
GROUP BY r.route_id, r.route_code, r.transit_mode
ORDER BY reminder_count DESC, r.route_code, r.transit_mode;
