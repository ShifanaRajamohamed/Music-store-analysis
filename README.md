# SQL Project: Music Store Analysis

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Analysis-4479A1?style=for-the-badge&logo=postgresql&logoColor=white)

## Overview

This project uses PostgreSQL to analyze an online digital music store database (derived from the Chinook sample dataset). It answers 15 business questions covering sales performance, top customers, popular genres, artists, songs, and geographic trends to support marketing and catalog decisions.

## Repository Structure

```text
.
├── analysis.sql              # 15 SQL analysis queries (Q1–Q15)
├── schema.sql                # PostgreSQL 12+ DDL matching ./dataset CSV files
├── music_store_db_backup     # PostgreSQL 14 custom-format pg_dump archive
├── MusicDatabaseSchema.png   # Entity-relationship diagram
├── dataset/                  # 11 normalized CSV source tables
│   ├── album.csv
│   ├── artist.csv
│   ├── customer.csv
│   ├── employee.csv
│   ├── genre.csv
│   ├── invoice.csv
│   ├── invoice_line.csv
│   ├── media_type.csv
│   ├── playlist.csv
│   ├── playlist_track.csv
│   └── track.csv
├── .gitattributes
├── .gitignore
└── README.md
```

## Database Schema

![Music Store Database Schema](MusicDatabaseSchema.png)

## Getting Started

You need **PostgreSQL 12+** (optionally with **pgAdmin 4**). First create an empty database:

```bash
createdb music_store
```

### Option 1: Restore the PostgreSQL Backup (Fastest)

Restore the included PostgreSQL 14 custom-format dump (`music_store_db_backup`):

```bash
pg_restore --no-owner --no-privileges -d music_store music_store_db_backup
```

### Option 2: Create Tables and Import CSV Files

1. Run [`schema.sql`](schema.sql) to create all 11 tables and foreign keys:

   ```bash
   psql -d music_store -f schema.sql
   ```

2. Import the CSV files from [`dataset/`](dataset/) in parent-before-child order using `psql`. Because `employee.csv` stores timestamps in `DD-MM-YYYY HH:MM` format while `invoice.csv` uses ISO `YYYY-MM-DD HH:MM:SS`, set `datestyle` accordingly:

   ```sql
   SET datestyle = 'ISO, DMY';

   \copy public.artist         FROM 'dataset/artist.csv'         WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.album          FROM 'dataset/album.csv'          WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.employee       FROM 'dataset/employee.csv'       WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.customer       FROM 'dataset/customer.csv'       WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.genre          FROM 'dataset/genre.csv'          WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.media_type     FROM 'dataset/media_type.csv'     WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.track          FROM 'dataset/track.csv'          WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.invoice        FROM 'dataset/invoice.csv'        WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.invoice_line   FROM 'dataset/invoice_line.csv'   WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.playlist       FROM 'dataset/playlist.csv'       WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   \copy public.playlist_track FROM 'dataset/playlist_track.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
   ```

   > **Note:** `schema.sql` uses `birthdate` (`employee`) and `billing_postal_code` (`invoice`) to match the CSV headers verbatim, and defers `fk_employee_reports_to` because row 1 of `employee.csv` references row 9. The legacy dump (`music_store_db_backup`) uses `birth_date` and `billing_postal` with `VARCHAR` IDs and `CHAR` name columns. All queries in [`analysis.sql`](analysis.sql) work cleanly against both.

### Run the Analysis

```bash
psql -d music_store -f analysis.sql
```

## Questions Answered

All 15 queries are documented and implemented in [`analysis.sql`](analysis.sql):

1. Who is the senior most employee based on job title?
2. Which countries have the most invoices?
3. What are the top 3 values of total invoice?
4. Which city has the highest total invoice revenue (best location for a Music Festival)?
5. Who is the best customer by total spending?
6. Who are all the Rock music listeners (email, name, and genre, ordered alphabetically by email)?
7. Which 10 artists have written the most Rock tracks?
8. Which tracks are longer than the average track length?
9. How much has each customer spent on each artist?
10. What is the most popular music genre in each country (including ties)?
11. Who is the top-spending customer in each country (including ties)?
12. Who are the most popular artists by purchases?
13. Which is the most popular song?
14. What are the average track prices of different genres?
15. Which countries have the most music purchases?

## Key Findings

Across 614 invoices totaling **\$4,709.43** (4,757 line items, 3,503 tracks, 59 customers):

| Metric | Finding |
| --- | --- |
| Senior-most employee (Q1) | Mohan Madan — Senior General Manager (`L7`) |
| Country with most invoices (Q2) | USA (131 invoices), followed by Canada (76) and Brazil (61) |
| Highest invoice totals (Q3) | \$23.76, \$19.80, and \$19.80 |
| Top city by revenue (Q4) | Prague (\$273.24) |
| Top customer overall (Q5) | František Wichterlová (\$144.54) |
| Rock music listeners (Q6) | 59 customers (all customers in the dataset) |
| Top Rock artists by catalog (Q7) | Led Zeppelin (114 tracks), U2 (112), Deep Purple (92) |
| Tracks longer than average (Q8) | 494 tracks exceed the 393,599 ms (~6m 34s) average |
| Highest customer–artist spend (Q9) | Hugh O'Reilly on Queen (\$27.72) |
| Top genre by country (Q10) | **Rock** in 23 of 24 countries; **Alternative & Punk** in Argentina (17 purchases) |
| Most popular artist by sales (Q12) | **Queen** (192 purchases), followed by Jimi Hendrix (187) |
| Most popular song (Q13) | **War Pigs** by Cake (31 purchases, `track_id` 3336) |
| Average track price by genre (Q14) | **\$1.99** for TV/video genres (Comedy, Drama, Sci Fi & Fantasy, Science Fiction, TV Shows); **\$0.99** for all 20 music genres (\$1.05 overall track average) |
| Top country by purchases (Q15) | **USA** (1,051 purchases), followed by Canada (541) and Brazil (432) |

## Conclusion

The analysis identifies Rock as the dominant genre, the USA as the largest market by both invoice count and track purchases, Prague as the highest-revenue city, and Queen as the top-selling artist. These insights can guide promotional event locations, inventory focus, and targeted marketing campaigns.

## Tools Used

* PostgreSQL
* pgAdmin 4