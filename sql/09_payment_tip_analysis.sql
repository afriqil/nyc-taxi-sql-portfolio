-- ============================================================
-- PROJECT: NYC Yellow Taxi SQL Portfolio
-- FILE: 09_payment_tip_analysis.sql
-- PURPOSE:
-- Analyze payment-method distribution and recorded tipping
-- behavior in NYC Yellow Taxi trips.
-- ============================================================


-- ------------------------------------------------------------
-- 1. Payment method distribution
-- ------------------------------------------------------------

WITH payment_summary AS (
    SELECT
        TRIM(payment_type) AS payment_type_code,

        CASE TRIM(payment_type)
            WHEN '0' THEN 'Flex Fare'
            WHEN '1' THEN 'Credit Card'
            WHEN '2' THEN 'Cash'
            WHEN '3' THEN 'No Charge'
            WHEN '4' THEN 'Dispute'
            WHEN '5' THEN 'Unknown'
            WHEN '6' THEN 'Voided Trip'
            ELSE 'Other / Missing'
        END AS payment_method,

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
        ) AS avg_trip_duration_minutes

    FROM
        `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021`

    GROUP BY
        payment_type_code,
        payment_method
),

overall_total AS (
    SELECT
        SUM(total_trips) AS all_trips
    FROM
        payment_summary
)

SELECT
    p.payment_type_code,
    p.payment_method,
    p.total_trips,

    ROUND(
        SAFE_DIVIDE(
            p.total_trips,
            o.all_trips
        ) * 100,
        2
    ) AS trip_share_percentage,

    ROUND(
        p.total_recorded_amount,
        2
    ) AS total_recorded_amount,

    ROUND(
        p.avg_recorded_amount_per_trip,
        2
    ) AS avg_recorded_amount_per_trip,

    ROUND(
        p.avg_trip_distance_miles,
        2
    ) AS avg_trip_distance_miles,

    ROUND(
        p.avg_trip_duration_minutes,
        2
    ) AS avg_trip_duration_minutes

FROM
    payment_summary AS p

CROSS JOIN
    overall_total AS o

ORDER BY
    p.total_trips DESC;