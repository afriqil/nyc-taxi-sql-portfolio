-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 01_data_understanding.sql
-- PURPOSE:
-- Understand the table structure, observation period,
-- row count, and monthly data coverage.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Inspect the table schema
-- ------------------------------------------------------------

SELECT
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM
    `bigquery-public-data.new_york_taxi_trips.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'tlc_yellow_trips_2021'
ORDER BY
    ordinal_position;


-- ------------------------------------------------------------
-- 2. Check the number of rows and date range
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_rows,
    MIN(pickup_datetime) AS earliest_pickup,
    MAX(pickup_datetime) AS latest_pickup
FROM
    `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021`;


-- ------------------------------------------------------------
-- 3. Check monthly data coverage
-- ------------------------------------------------------------

SELECT
    EXTRACT(MONTH FROM pickup_datetime) AS pickup_month,
    COUNT(*) AS total_trips,
    MIN(DATE(pickup_datetime)) AS first_date,
    MAX(DATE(pickup_datetime)) AS last_date
FROM
    `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021`
WHERE
    pickup_datetime >= TIMESTAMP('2021-01-01')
    AND pickup_datetime < TIMESTAMP('2022-01-01')
GROUP BY
    pickup_month
ORDER BY
    pickup_month;