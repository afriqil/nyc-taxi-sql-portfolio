-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 08_route_analysis.sql
-- PURPOSE:
-- Analyze frequently traveled pickup-to-dropoff routes
-- and compare their recorded transaction characteristics.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Rank routes by total trip volume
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

route_summary AS (
    SELECT
        t.pickup_location_id,
        pickup_zone.zone_name AS pickup_zone,
        pickup_zone.borough AS pickup_borough,

        t.dropoff_location_id,
        dropoff_zone.zone_name AS dropoff_zone,
        dropoff_zone.borough AS dropoff_borough,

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
            SUM(t.trip_distance)
        ) AS recorded_amount_per_mile,

        SAFE_DIVIDE(
            SUM(t.total_amount),
            SUM(t.trip_duration_minutes)
        ) AS recorded_amount_per_minute

    FROM
        `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS t

    INNER JOIN
        unique_zones AS pickup_zone
        ON t.pickup_location_id = pickup_zone.zone_id

    INNER JOIN
        unique_zones AS dropoff_zone
        ON t.dropoff_location_id = dropoff_zone.zone_id

    GROUP BY
        t.pickup_location_id,
        pickup_zone.zone_name,
        pickup_zone.borough,
        t.dropoff_location_id,
        dropoff_zone.zone_name,
        dropoff_zone.borough
)

SELECT
    pickup_location_id,
    pickup_zone,
    pickup_borough,

    dropoff_location_id,
    dropoff_zone,
    dropoff_borough,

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
        recorded_amount_per_mile,
        2
    ) AS recorded_amount_per_mile,

    ROUND(
        recorded_amount_per_minute,
        2
    ) AS recorded_amount_per_minute

FROM
    route_summary

ORDER BY
    total_trips DESC

LIMIT 20;