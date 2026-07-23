CREATE OR REPLACE VIEW
`nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021` AS

WITH prepared_trips AS (
    SELECT
        vendor_id,
        pickup_datetime,
        dropoff_datetime,
        passenger_count,

        CAST(trip_distance AS FLOAT64) AS trip_distance,

        rate_code,
        store_and_fwd_flag,
        payment_type,

        CAST(fare_amount AS FLOAT64) AS fare_amount,
        CAST(extra AS FLOAT64) AS extra,
        CAST(mta_tax AS FLOAT64) AS mta_tax,
        CAST(tip_amount AS FLOAT64) AS tip_amount,
        CAST(tolls_amount AS FLOAT64) AS tolls_amount,
        CAST(imp_surcharge AS FLOAT64) AS imp_surcharge,
        CAST(airport_fee AS FLOAT64) AS airport_fee,
        CAST(total_amount AS FLOAT64) AS total_amount,

        pickup_location_id,
        dropoff_location_id,

        TIMESTAMP_DIFF(
            dropoff_datetime,
            pickup_datetime,
            SECOND
        ) / 60.0 AS trip_duration_minutes,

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
    *,

    DATE(pickup_datetime) AS pickup_date,

    EXTRACT(MONTH FROM pickup_datetime) AS pickup_month,

    EXTRACT(DAYOFWEEK FROM pickup_datetime) AS pickup_day_number,

    FORMAT_TIMESTAMP(
        '%A',
        pickup_datetime
    ) AS pickup_day_name,

    EXTRACT(HOUR FROM pickup_datetime) AS pickup_hour,

    CASE
        WHEN EXTRACT(DAYOFWEEK FROM pickup_datetime) IN (1, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,

    SAFE_DIVIDE(
        total_amount,
        trip_distance
    ) AS amount_per_mile,

    SAFE_DIVIDE(
        total_amount,
        trip_duration_minutes
    ) AS amount_per_minute

FROM prepared_trips

WHERE
    trip_duration_minutes <= 180
    AND trip_distance <= 100
    AND avg_speed_mph <= 80
    AND total_amount <= 1000;