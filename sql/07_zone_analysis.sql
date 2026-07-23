-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 07_zone_analysis.sql
-- PURPOSE:
-- Identify the taxi-zone reference table and analyze
-- trip demand by pickup location.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Find taxi-zone-related tables
-- ------------------------------------------------------------

SELECT
    table_name
FROM
    `bigquery-public-data.new_york_taxi_trips.INFORMATION_SCHEMA.TABLES`
WHERE
    LOWER(table_name) LIKE '%zone%'
ORDER BY
    table_name;


-- ------------------------------------------------------------
-- 2. Inspect taxi zone table structure
-- ------------------------------------------------------------

SELECT
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM
    `bigquery-public-data.new_york_taxi_trips.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'taxi_zone_geom'
ORDER BY
    ordinal_position;


-- ------------------------------------------------------------
-- 3. Validate pickup-zone join coverage
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_trips,

    COUNTIF(
        z.zone_id IS NOT NULL
    ) AS matched_trips,

    COUNTIF(
        z.zone_id IS NULL
    ) AS unmatched_trips,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(z.zone_id IS NOT NULL),
            COUNT(*)
        ) * 100,
        2
    ) AS match_percentage

FROM
    `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS t

LEFT JOIN
    `bigquery-public-data.new_york_taxi_trips.taxi_zone_geom` AS z
    ON t.pickup_location_id = z.zone_id;


-- ------------------------------------------------------------
-- 4. Check duplicate zone IDs
-- ------------------------------------------------------------

SELECT
    zone_id,
    COUNT(*) AS row_count,
    COUNT(DISTINCT zone_name) AS distinct_zone_names,
    COUNT(DISTINCT borough) AS distinct_boroughs
FROM
    `bigquery-public-data.new_york_taxi_trips.taxi_zone_geom`
GROUP BY
    zone_id
HAVING
    COUNT(*) > 1
ORDER BY
    row_count DESC,
    zone_id;


-- ------------------------------------------------------------
-- 5. Identify unmatched pickup location IDs
-- ------------------------------------------------------------

WITH unique_zones AS (
    SELECT DISTINCT
        zone_id
    FROM
        `bigquery-public-data.new_york_taxi_trips.taxi_zone_geom`
    WHERE
        zone_id IS NOT NULL
)

SELECT
    t.pickup_location_id,
    COUNT(*) AS total_trips
FROM
    `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS t

LEFT JOIN
    unique_zones AS z
    ON t.pickup_location_id = z.zone_id

WHERE
    z.zone_id IS NULL

GROUP BY
    t.pickup_location_id

ORDER BY
    total_trips DESC;


-- ------------------------------------------------------------
-- 6. Validate join using one row per zone ID
-- ------------------------------------------------------------

WITH unique_zones AS (
    SELECT
        zone_id,
        ANY_VALUE(zone_name) AS zone_name,
        ANY_VALUE(borough) AS borough
    FROM
        `bigquery-public-data.new_york_taxi_trips.taxi_zone_geom`
    WHERE
        zone_id IS NOT NULL
    GROUP BY
        zone_id
)

SELECT
    COUNT(*) AS total_trips,

    COUNTIF(
        z.zone_id IS NOT NULL
    ) AS matched_trips,

    COUNTIF(
        z.zone_id IS NULL
    ) AS unmatched_trips,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(z.zone_id IS NOT NULL),
            COUNT(*)
        ) * 100,
        2
    ) AS match_percentage

FROM
    `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS t

LEFT JOIN
    unique_zones AS z
    ON t.pickup_location_id = z.zone_id;


-- ------------------------------------------------------------
-- 7. Analyze trip demand by pickup zone
-- ------------------------------------------------------------

WITH unique_zones AS (
    SELECT
        zone_id,
        ANY_VALUE(zone_name) AS zone_name,
        ANY_VALUE(borough) AS borough
    FROM
        `bigquery-public-data.new_york_taxi_trips.taxi_zone_geom`
    WHERE
        zone_id IS NOT NULL
    GROUP BY
        zone_id
),

zone_summary AS (
    SELECT
        t.pickup_location_id,

        COALESCE(
            z.zone_name,
            'Unknown / Unmapped'
        ) AS pickup_zone,

        COALESCE(
            z.borough,
            'Unknown / Unmapped'
        ) AS borough,

        COUNT(*) AS total_trips,

        COUNT(
            DISTINCT t.pickup_date
        ) AS active_days,

        SUM(
            t.total_amount
        ) AS total_recorded_amount,

        AVG(
            t.total_amount
        ) AS avg_recorded_amount_per_trip,

        AVG(
            t.trip_distance
        ) AS avg_trip_distance_miles,

        AVG(
            t.trip_duration_minutes
        ) AS avg_trip_duration_minutes,

        SAFE_DIVIDE(
            SUM(t.total_amount),
            SUM(t.trip_duration_minutes)
        ) AS recorded_amount_per_minute

    FROM
        `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS t

    LEFT JOIN
        unique_zones AS z
        ON t.pickup_location_id = z.zone_id

    GROUP BY
        t.pickup_location_id,
        pickup_zone,
        borough
)

SELECT
    pickup_location_id,
    pickup_zone,
    borough,
    total_trips,

    ROUND(
        SAFE_DIVIDE(
            total_trips,
            active_days
        ),
        2
    ) AS avg_daily_trips,

    ROUND(
        total_recorded_amount,
        2
    ) AS total_recorded_amount,

    ROUND(
        avg_recorded_amount_per_trip,
        2
    ) AS avg_recorded_amount_per_trip,

    ROUND(
        avg_trip_distance_miles,
        2
    ) AS avg_trip_distance_miles,

    ROUND(
        avg_trip_duration_minutes,
        2
    ) AS avg_trip_duration_minutes,

    ROUND(
        recorded_amount_per_minute,
        2
    ) AS recorded_amount_per_minute

FROM
    zone_summary

ORDER BY
    total_trips DESC

LIMIT 20;



-- ------------------------------------------------------------
-- 8. Rank pickup zones by total recorded amount
-- ------------------------------------------------------------

WITH unique_zones AS (
    SELECT
        zone_id,
        ANY_VALUE(zone_name) AS zone_name,
        ANY_VALUE(borough) AS borough
    FROM
        `bigquery-public-data.new_york_taxi_trips.taxi_zone_geom`
    WHERE
        zone_id IS NOT NULL
    GROUP BY
        zone_id
),

zone_summary AS (
    SELECT
        t.pickup_location_id,

        COALESCE(
            z.zone_name,
            'Unknown / Unmapped'
        ) AS pickup_zone,

        COALESCE(
            z.borough,
            'Unknown / Unmapped'
        ) AS borough,

        COUNT(*) AS total_trips,

        SUM(
            t.total_amount
        ) AS total_recorded_amount,

        AVG(
            t.total_amount
        ) AS avg_recorded_amount_per_trip,

        AVG(
            t.trip_distance
        ) AS avg_trip_distance_miles,

        AVG(
            t.trip_duration_minutes
        ) AS avg_trip_duration_minutes,

        SAFE_DIVIDE(
            SUM(t.total_amount),
            SUM(t.trip_duration_minutes)
        ) AS recorded_amount_per_minute

    FROM
        `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS t

    LEFT JOIN
        unique_zones AS z
        ON t.pickup_location_id = z.zone_id

    GROUP BY
        t.pickup_location_id,
        pickup_zone,
        borough
)

SELECT
    pickup_location_id,
    pickup_zone,
    borough,
    total_trips,

    ROUND(
        total_recorded_amount,
        2
    ) AS total_recorded_amount,

    ROUND(
        avg_recorded_amount_per_trip,
        2
    ) AS avg_recorded_amount_per_trip,

    ROUND(
        avg_trip_distance_miles,
        2
    ) AS avg_trip_distance_miles,

    ROUND(
        avg_trip_duration_minutes,
        2
    ) AS avg_trip_duration_minutes,

    ROUND(
        recorded_amount_per_minute,
        2
    ) AS recorded_amount_per_minute

FROM
    zone_summary

WHERE
    pickup_zone != 'Unknown / Unmapped'

ORDER BY
    total_recorded_amount DESC

LIMIT 20;




-- ------------------------------------------------------------
-- 9. Rank high-volume zones by recorded amount per minute
-- ------------------------------------------------------------

WITH unique_zones AS (
    SELECT
        zone_id,
        ANY_VALUE(zone_name) AS zone_name,
        ANY_VALUE(borough) AS borough
    FROM
        `bigquery-public-data.new_york_taxi_trips.taxi_zone_geom`
    WHERE
        zone_id IS NOT NULL
    GROUP BY
        zone_id
),

zone_summary AS (
    SELECT
        t.pickup_location_id,
        z.zone_name AS pickup_zone,
        z.borough,

        COUNT(*) AS total_trips,

        SUM(
            t.total_amount
        ) AS total_recorded_amount,

        AVG(
            t.total_amount
        ) AS avg_recorded_amount_per_trip,

        AVG(
            t.trip_distance
        ) AS avg_trip_distance_miles,

        AVG(
            t.trip_duration_minutes
        ) AS avg_trip_duration_minutes,

        SAFE_DIVIDE(
            SUM(t.total_amount),
            SUM(t.trip_duration_minutes)
        ) AS recorded_amount_per_minute

    FROM
        `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS t

    INNER JOIN
        unique_zones AS z
        ON t.pickup_location_id = z.zone_id

    GROUP BY
        t.pickup_location_id,
        pickup_zone,
        borough
)

SELECT
    pickup_location_id,
    pickup_zone,
    borough,
    total_trips,

    ROUND(
        total_recorded_amount,
        2
    ) AS total_recorded_amount,

    ROUND(
        avg_recorded_amount_per_trip,
        2
    ) AS avg_recorded_amount_per_trip,

    ROUND(
        avg_trip_distance_miles,
        2
    ) AS avg_trip_distance_miles,

    ROUND(
        avg_trip_duration_minutes,
        2
    ) AS avg_trip_duration_minutes,

    ROUND(
        recorded_amount_per_minute,
        2
    ) AS recorded_amount_per_minute

FROM
    zone_summary

WHERE
    total_trips >= 100000

ORDER BY
    recorded_amount_per_minute DESC

LIMIT 20;