-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 05_monthly_analysis.sql
-- PURPOSE:
-- Analyze monthly trip demand, recorded transaction amount,
-- trip characteristics, and month-over-month growth.
-- ============================================================


WITH monthly_summary AS (
    SELECT
        DATE_TRUNC(
            pickup_date,
            MONTH
        ) AS trip_month,

        COUNT(*) AS total_trips,

        SUM(
            total_amount
        ) AS total_recorded_amount,

        AVG(
            total_amount
        ) AS avg_recorded_amount_per_trip,

        AVG(
            trip_distance
        ) AS avg_trip_distance_miles,

        AVG(
            trip_duration_minutes
        ) AS avg_trip_duration_minutes,

        SAFE_DIVIDE(
            SUM(total_amount),
            SUM(trip_distance)
        ) AS recorded_amount_per_mile,

        SAFE_DIVIDE(
            SUM(total_amount),
            SUM(trip_duration_minutes)
        ) AS recorded_amount_per_minute

    FROM
        `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021`

    GROUP BY
        trip_month
),


monthly_comparison AS (
    SELECT
        *,

        LAG(total_trips) OVER (
            ORDER BY trip_month
        ) AS previous_month_trips,

        LAG(total_recorded_amount) OVER (
            ORDER BY trip_month
        ) AS previous_month_amount

    FROM
        monthly_summary
)


SELECT
    FORMAT_DATE(
        '%Y-%m',
        trip_month
    ) AS year_month,

    FORMAT_DATE(
        '%B',
        trip_month
    ) AS month_name,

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
    ) AS recorded_amount_per_minute,

    ROUND(
        SAFE_DIVIDE(
            total_trips - previous_month_trips,
            previous_month_trips
        ) * 100,
        2
    ) AS trip_growth_mom_percentage,

    ROUND(
        SAFE_DIVIDE(
            total_recorded_amount - previous_month_amount,
            previous_month_amount
        ) * 100,
        2
    ) AS amount_growth_mom_percentage

FROM
    monthly_comparison

ORDER BY
    trip_month;