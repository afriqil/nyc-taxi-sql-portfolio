-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 06_daily_hourly_demand_analysis.sql
-- PURPOSE:
-- Compare daily demand, weekday versus weekend activity,
-- and hourly trip patterns.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Monthly trips normalized by number of active days
-- ------------------------------------------------------------

WITH monthly_daily_summary AS (
    SELECT
        DATE_TRUNC(
            pickup_date,
            MONTH
        ) AS trip_month,

        COUNT(*) AS total_trips,

        COUNT(
            DISTINCT pickup_date
        ) AS active_days

    FROM
        `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021`

    GROUP BY
        trip_month
)

SELECT
    FORMAT_DATE(
        '%Y-%m',
        trip_month
    ) AS year_month,

    total_trips,
    active_days,

    ROUND(
        SAFE_DIVIDE(
            total_trips,
            active_days
        ),
        2
    ) AS avg_daily_trips

FROM
    monthly_daily_summary

ORDER BY
    trip_month;