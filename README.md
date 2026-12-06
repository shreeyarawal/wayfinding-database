# Way Finding

**MAC 250 · Custom Application Database Architecture**  
**Shreeya Rawal**

## Live Demo: [Run Way Finding in DB Fiddle](https://www.db-fiddle.com/f/go1Y9mfRHkFfYb6BQWpch2/1)

Way Finding is a MySQL database project for a New York City transit app. It models three commuter needs: saving subway and bus routes, scheduling weekly commute reminders, and identifying service alerts that affect saved routes. The included SQL script demonstrates these features with fictional riders and service alerts.

## Repository structure

| File | Contents |
| --- | --- |
| [wayfinding.dbml](wayfinding.dbml) | Editable DBML source for the entity–relationship diagram |
| [wayfinding_erd.pdf](wayfinding_erd.pdf) | PDF export of the ERD canvas |
| [wayfinding.sql](wayfinding.sql) | MySQL table definitions, five sample rows per table, and three analytical queries |

## Database design

```mermaid
erDiagram
    direction LR
    RIDERS ||--o{ SAVED_ROUTES : saves
    ROUTES ||--o{ SAVED_ROUTES : appears_in
    SAVED_ROUTES ||--o{ COMMUTE_REMINDERS : schedules
    ROUTES ||--o{ SERVICE_ALERTS : has
```

*Figure 1. Relationships among the five tables. The [full ERD](wayfinding_erd.pdf) shows the columns, keys, and data types.*

| Table | What each row represents |
| --- | --- |
| `riders` | A rider with a unique email address |
| `routes` | A transit route identified by its mode and route code |
| `saved_routes` | One rider saving one route |
| `commute_reminders` | A weekly reminder for a saved route, with a weekday and New York local time |
| `service_alerts` | A route advisory with a start time and an optional end time |

The schema keeps rider and route details in their own tables. The `saved_routes` junction table resolves their many-to-many relationship and uses `(rider_id, route_id)` as its primary key. The reminder table references that same pair, so a rider can schedule a reminder only for a route they have saved.

## Analytical queries and sample results

| Query | What it answers | Result from the sample dataset |
| --- | --- | --- |
| Route popularity | How many riders saved each route? | The 7 train ranked first with two saves. The B62 appeared with zero saves. |
| Riders affected by active alerts | Which riders had saved a route with an active alert at 8:30 a.m. on December 14, 2026? | Three rider–alert matches across the 7 train and Q32 bus, involving two riders. |
| Monday reminder demand | Which routes had reminders scheduled for Monday? | The 7 train had two reminders, with the earliest at 7:30 a.m. The E train had one at 7:45 a.m. |

Query 1 uses a `LEFT JOIN` to include routes with zero saves. Query 2 matches alerts to saved routes and compares the demo time with each alert’s active window. Query 3 groups Monday reminders by route and reports reminder counts, distinct riders, and the earliest reminder time.

## Run the project

**MySQL.** Open [wayfinding.sql](wayfinding.sql) in your SQL client and execute the full script once against a fresh `wayfinding` schema. The script creates five tables, loads 25 sample rows, and returns three result sets.

**DB Fiddle.** Select MySQL. Paste the table definitions and inserts into **Schema SQL**, starting at `CREATE TABLE riders`. Paste everything from `-- Query 1` onward into **Query SQL**, then select **Run**. The three result sets above were verified using this setup.
