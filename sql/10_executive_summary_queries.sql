-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 10_executive_summary_queries.sql
-- PURPOSE:
-- Produce concise KPI outputs summarizing the main findings.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Overall project KPIs
-- ------------------------------------------------------------

SELECT
    COUNT(*) AS total_cleaned_trips,

    COUNT(
        DISTINCT pickup_date
    ) AS total_active_days,

    ROUND(
        SAFE_DIVIDE(
            COUNT(*),
            COUNT(DISTINCT pickup_date)
        ),
        2
    ) AS avg_daily_trips,

    ROUND(
        SUM(total_amount),
        2
    ) AS total_recorded_amount,

    ROUND(
        AVG(total_amount),
        2
    ) AS avg_recorded_amount_per_trip,

    ROUND(
        AVG(trip_distance),
        2
    ) AS avg_trip_distance_miles,

    ROUND(
        AVG(trip_duration_minutes),
        2
    ) AS avg_trip_duration_minutes,

    ROUND(
        SAFE_DIVIDE(
            SUM(total_amount),
            SUM(trip_distance)
        ),
        2
    ) AS recorded_amount_per_mile,

    ROUND(
        SAFE_DIVIDE(
            SUM(total_amount),
            SUM(trip_duration_minutes)
        ),
        2
    ) AS recorded_amount_per_minute

FROM
    `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021`;