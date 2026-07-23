-- ============================================================
-- FILE: 04_validate_cleaned_view.sql
-- PURPOSE:
-- Confirm that the cleaned view follows the cleaning rules.
-- ============================================================

SELECT
    COUNT(*) AS cleaned_rows,

    MIN(pickup_datetime) AS earliest_pickup,

    MAX(pickup_datetime) AS latest_pickup,

    ROUND(
        MIN(trip_distance),
        2
    ) AS minimum_distance,

    ROUND(
        MAX(trip_distance),
        2
    ) AS maximum_distance,

    ROUND(
        MAX(trip_duration_minutes),
        2
    ) AS maximum_duration,

    ROUND(
        MAX(avg_speed_mph),
        2
    ) AS maximum_speed,

    ROUND(
        MAX(total_amount),
        2
    ) AS maximum_total_amount

FROM
    `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021`;