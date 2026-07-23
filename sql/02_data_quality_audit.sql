-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 02_data_quality_audit.sql
-- PURPOSE:
-- Identify missing values, invalid trips, and extreme values
-- before creating the cleaned analytical view.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Basic data quality audit
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_rows,

    COUNTIF(
        pickup_datetime IS NULL
    ) AS null_pickup_datetime,

    COUNTIF(
        dropoff_datetime IS NULL
    ) AS null_dropoff_datetime,

    COUNTIF(
        pickup_datetime < TIMESTAMP('2021-01-01')
        OR pickup_datetime >= TIMESTAMP('2022-01-01')
    ) AS pickup_outside_2021,

    COUNTIF(
        dropoff_datetime <= pickup_datetime
    ) AS invalid_trip_duration,

    COUNTIF(
        trip_distance <= 0
    ) AS nonpositive_distance,

    COUNTIF(
        fare_amount <= 0
    ) AS nonpositive_fare,

    COUNTIF(
        total_amount <= 0
    ) AS nonpositive_total_amount,

    COUNTIF(
        passenger_count = 0
    ) AS zero_passenger,

    COUNTIF(
        passenger_count IS NULL
    ) AS null_passenger,

    COUNTIF(
        pickup_location_id IS NULL
        OR dropoff_location_id IS NULL
    ) AS missing_location

FROM
    `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021`;


-- ------------------------------------------------------------
-- 2. Calculate rows retained after basic validation
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_raw_rows,

    COUNTIF(
        pickup_datetime >= TIMESTAMP('2021-01-01')
        AND pickup_datetime < TIMESTAMP('2022-01-01')
        AND dropoff_datetime > pickup_datetime
        AND trip_distance > 0
        AND fare_amount > 0
        AND total_amount > 0
    ) AS valid_rows,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(
                pickup_datetime >= TIMESTAMP('2021-01-01')
                AND pickup_datetime < TIMESTAMP('2022-01-01')
                AND dropoff_datetime > pickup_datetime
                AND trip_distance > 0
                AND fare_amount > 0
                AND total_amount > 0
            ),
            COUNT(*)
        ) * 100,
        2
    ) AS retained_percentage

FROM
    `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021`;


-- ------------------------------------------------------------
-- 3. Inspect distributions and extreme values
-- ------------------------------------------------------------

WITH valid_trips AS (
    SELECT
        CAST(trip_distance AS FLOAT64) AS trip_distance,

        TIMESTAMP_DIFF(
            dropoff_datetime,
            pickup_datetime,
            SECOND
        ) / 60.0 AS duration_minutes,

        CAST(total_amount AS FLOAT64) AS total_amount,

        SAFE_DIVIDE(
            CAST(trip_distance AS FLOAT64),
            TIMESTAMP_DIFF(
                dropoff_datetime,
                pickup_datetime,
                SECOND
            ) / 3600.0
        ) AS avg_speed_mph

    FROM
        `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021`

    WHERE
        pickup_datetime >= TIMESTAMP('2021-01-01')
        AND pickup_datetime < TIMESTAMP('2022-01-01')
        AND dropoff_datetime > pickup_datetime
        AND trip_distance > 0
        AND fare_amount > 0
        AND total_amount > 0
)

SELECT
    COUNT(*) AS valid_rows,

    ROUND(
        APPROX_QUANTILES(duration_minutes, 100)[OFFSET(50)],
        2
    ) AS median_duration_minutes,

    ROUND(
        APPROX_QUANTILES(duration_minutes, 100)[OFFSET(95)],
        2
    ) AS p95_duration_minutes,

    ROUND(
        APPROX_QUANTILES(duration_minutes, 100)[OFFSET(99)],
        2
    ) AS p99_duration_minutes,

    ROUND(
        MAX(duration_minutes),
        2
    ) AS max_duration_minutes,

    ROUND(
        APPROX_QUANTILES(trip_distance, 100)[OFFSET(50)],
        2
    ) AS median_distance,

    ROUND(
        APPROX_QUANTILES(trip_distance, 100)[OFFSET(95)],
        2
    ) AS p95_distance,

    ROUND(
        APPROX_QUANTILES(trip_distance, 100)[OFFSET(99)],
        2
    ) AS p99_distance,

    ROUND(
        MAX(trip_distance),
        2
    ) AS max_distance,

    ROUND(
        APPROX_QUANTILES(avg_speed_mph, 100)[OFFSET(50)],
        2
    ) AS median_speed_mph,

    ROUND(
        APPROX_QUANTILES(avg_speed_mph, 100)[OFFSET(95)],
        2
    ) AS p95_speed_mph,

    ROUND(
        APPROX_QUANTILES(avg_speed_mph, 100)[OFFSET(99)],
        2
    ) AS p99_speed_mph,

    ROUND(
        MAX(avg_speed_mph),
        2
    ) AS max_speed_mph,

    ROUND(
        APPROX_QUANTILES(total_amount, 100)[OFFSET(99)],
        2
    ) AS p99_total_amount,

    ROUND(
        MAX(total_amount),
        2
    ) AS max_total_amount

FROM valid_trips;


-- ------------------------------------------------------------
-- 4. Count candidate outliers based on project assumptions
-- ------------------------------------------------------------

WITH valid_trips AS (
    SELECT
        CAST(trip_distance AS FLOAT64) AS trip_distance,

        TIMESTAMP_DIFF(
            dropoff_datetime,
            pickup_datetime,
            SECOND
        ) / 60.0 AS duration_minutes,

        CAST(total_amount AS FLOAT64) AS total_amount,

        SAFE_DIVIDE(
            CAST(trip_distance AS FLOAT64),
            TIMESTAMP_DIFF(
                dropoff_datetime,
                pickup_datetime,
                SECOND
            ) / 3600.0
        ) AS avg_speed_mph

    FROM
        `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021`

    WHERE
        pickup_datetime >= TIMESTAMP('2021-01-01')
        AND pickup_datetime < TIMESTAMP('2022-01-01')
        AND dropoff_datetime > pickup_datetime
        AND trip_distance > 0
        AND fare_amount > 0
        AND total_amount > 0
)

SELECT
    COUNT(*) AS valid_rows,

    COUNTIF(
        duration_minutes > 180
    ) AS duration_above_3_hours,

    COUNTIF(
        trip_distance > 100
    ) AS distance_above_100_miles,

    COUNTIF(
        avg_speed_mph > 80
    ) AS speed_above_80_mph,

    COUNTIF(
        total_amount > 1000
    ) AS total_amount_above_1000,

    COUNTIF(
        duration_minutes > 180
        OR trip_distance > 100
        OR avg_speed_mph > 80
        OR total_amount > 1000
    ) AS total_candidate_outliers

FROM valid_trips;