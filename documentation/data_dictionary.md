# Data Dictionary

## Project Information

**Project:** NYC Yellow Taxi SQL Portfolio  
**Analysis Period:** January 1, 2021 – December 31, 2021  
**Platform:** Google BigQuery  
**SQL Dialect:** GoogleSQL  
**Unit of Analysis:** One recorded Yellow Taxi trip  

## Data Sources

This project uses two tables from the Google BigQuery public dataset.

### Trip Data

```text
bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021
```

This table contains Yellow Taxi trip records, including pickup and drop-off times, trip distance, fare components, payment method, and pickup and drop-off location IDs.

### Taxi Zone Reference

```text
bigquery-public-data.new_york_taxi_trips.taxi_zone_geom
```

This table maps taxi zone IDs to zone names and boroughs.

## Cleaned Analytical View

All analyses use the following cleaned view:

```text
nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021
```

The view contains valid trips within the 2021 analysis period and excludes records that do not satisfy the project cleaning rules.

---

## Original Trip Columns

| Column | Data Type | Description |
|---|---|---|
| `vendor_id` | STRING | Identifier of the technology provider that submitted the trip record. |
| `pickup_datetime` | TIMESTAMP | Date and time when the taxi meter was activated. |
| `dropoff_datetime` | TIMESTAMP | Date and time when the taxi meter was deactivated. |
| `passenger_count` | INT64 | Number of passengers reported for the trip. This field may contain zero or null values. |
| `trip_distance` | FLOAT64 | Recorded trip distance in miles. Originally stored as NUMERIC and converted to FLOAT64 in the cleaned view. |
| `rate_code` | STRING | Rate category applied at the end of the trip. |
| `store_and_fwd_flag` | STRING | Indicates whether the trip record was temporarily stored before being sent to the data provider. |
| `payment_type` | STRING | Code representing the recorded payment method. |
| `fare_amount` | FLOAT64 | Metered fare amount before additional charges. |
| `extra` | FLOAT64 | Additional miscellaneous charges recorded for the trip. |
| `mta_tax` | FLOAT64 | MTA tax recorded for the trip. |
| `tip_amount` | FLOAT64 | Recorded tip amount. Credit-card tips are captured automatically, while cash tips may not be fully recorded. |
| `tolls_amount` | FLOAT64 | Total toll charges recorded for the trip. |
| `imp_surcharge` | FLOAT64 | Improvement surcharge recorded for the trip. |
| `airport_fee` | FLOAT64 | Airport-related fee recorded for eligible trips. |
| `total_amount` | FLOAT64 | Total transaction amount recorded for the trip. |
| `pickup_location_id` | STRING | Taxi zone ID where the trip started. |
| `dropoff_location_id` | STRING | Taxi zone ID where the trip ended. |
| `data_file_year` | INT64 | Year associated with the source data file. |
| `data_file_month` | INT64 | Month associated with the source data file. |

---

## Derived Columns

The following columns were created in the cleaned analytical view.

| Column | Data Type | Description |
|---|---|---|
| `trip_duration_minutes` | FLOAT64 | Trip duration calculated from pickup and drop-off timestamps, expressed in minutes. |
| `avg_speed_mph` | FLOAT64 | Average occupied-trip speed calculated by dividing trip distance by trip duration in hours. |
| `pickup_date` | DATE | Calendar date of the pickup. |
| `pickup_month` | INT64 | Numeric pickup month from 1 to 12. |
| `pickup_day_number` | INT64 | Numeric day of the week produced by BigQuery, where Sunday is 1 and Saturday is 7. |
| `pickup_day_name` | STRING | Name of the pickup day, such as Monday or Tuesday. |
| `pickup_hour` | INT64 | Pickup hour from 0 to 23. |
| `day_type` | STRING | Classification of the pickup date as `Weekday` or `Weekend`. |
| `amount_per_mile` | FLOAT64 | Recorded total amount divided by trip distance. |
| `amount_per_minute` | FLOAT64 | Recorded total amount divided by occupied-trip duration. |

---

## Taxi Zone Columns

| Column | Data Type | Description |
|---|---|---|
| `zone_id` | STRING | Identifier used to join taxi trips with the taxi zone reference table. |
| `zone_name` | STRING | Name of the taxi zone. |
| `borough` | STRING | New York City borough associated with the taxi zone. |
| `zone_geom` | GEOGRAPHY | Geographic boundary of the taxi zone. This field was not used in the current analysis. |

---

## Payment Type Mapping

The following mapping was used in the SQL analysis:

| Code | Payment Method |
|---|---|
| `0` | Flex Fare |
| `1` | Credit Card |
| `2` | Cash |
| `3` | No Charge |
| `4` | Dispute |
| `5` | Unknown |
| `6` | Voided Trip |
| Other or null | Other / Missing |

---

## Main Analytical Metrics

| Metric | Calculation | Interpretation |
|---|---|---|
| `total_trips` | `COUNT(*)` | Number of recorded trips in the selected group. |
| `avg_daily_trips` | Total trips divided by distinct active days | Average number of trips per calendar day. |
| `total_recorded_amount` | `SUM(total_amount)` | Total transaction value recorded in the dataset. |
| `avg_recorded_amount_per_trip` | `AVG(total_amount)` | Average recorded transaction value per trip. |
| `avg_trip_distance_miles` | `AVG(trip_distance)` | Average trip distance in miles. |
| `avg_trip_duration_minutes` | `AVG(trip_duration_minutes)` | Average occupied-trip duration in minutes. |
| `recorded_amount_per_mile` | Total recorded amount divided by total distance | Aggregated recorded transaction value per mile. |
| `recorded_amount_per_minute` | Total recorded amount divided by total occupied-trip minutes | Aggregated transaction value per minute while a passenger was in the taxi. |
| `trip_growth_mom_percentage` | Change in monthly trips divided by previous-month trips | Month-over-month trip-volume growth. |
| `amount_growth_mom_percentage` | Change in monthly recorded amount divided by previous-month amount | Month-over-month transaction-value growth. |
| `positive_tip_trip_percentage` | Card trips with positive tips divided by all card trips | Share of credit-card trips recording a positive tip. |
| `tip_to_fare_percentage` | Total recorded tips divided by total metered fares | Aggregate ratio of recorded tip amount to fare amount. |

---

## Data Quality Summary

The original Yellow Taxi table contained:

- **30,904,297 raw trip records**
- **30,328,401 records** after basic validation
- **30,222,103 records** after applying the final outlier rules
- **97.79% of the original data** retained in the cleaned analytical view

The data quality audit identified:

- 374 pickups outside the 2021 analysis period
- 59,496 trips with zero or negative duration
- 407,811 trips with zero or negative distance
- 152,710 trips with zero or negative fare
- 146,951 trips with zero or negative total amount
- 703,955 trips with zero passengers
- 1,478,695 trips with null passenger counts
- No missing pickup or drop-off location IDs

These issue categories may overlap because a single record can contain more than one data-quality problem.

---

## Zone Mapping Notes

The taxi zone reference table contained duplicated records for:

- Zone ID `103`
- Zone ID `56`

The duplicate rows had the same zone name and borough. The zone reference table was therefore deduplicated to one row per `zone_id` before being joined to the trip data.

The final pickup-zone join produced:

- **29,943,473 matched trips**
- **278,630 unmatched trips**
- **99.08% zone-mapping coverage**

The main unmatched pickup location IDs were:

| Pickup Location ID | Total Trips |
|---|---:|
| `264` | 210,487 |
| `265` | 67,789 |
| `57` | 339 |
| `105` | 15 |

Unmatched locations were classified as `Unknown / Unmapped` where relevant.

---

## Important Interpretation Notes

- `total_amount` represents the transaction amount recorded in the dataset. It is not equivalent to driver profit or net income.
- `total_amount` may include fare, tip, toll, tax, surcharge, and other recorded components.
- `recorded_amount_per_minute` measures only the occupied-trip duration.
- The per-minute metric excludes passenger waiting time, empty vehicle travel, airport queues, driver breaks, and other non-passenger time.
- The analysis therefore does not measure actual driver earnings per working minute.
- The project uses aggregate ratios such as `SUM(total_amount) / SUM(trip_distance)` rather than averaging individual trip-level ratios.
- Aggregate ratios reduce the excessive influence of extremely short trips with very small denominators.
- The tip analysis focuses on credit-card trips because credit-card tips are recorded automatically.
- Cash tips may not be fully recorded and should not be directly compared with credit-card tips.
- Pickup and drop-off IDs that could not be matched to the zone reference table were classified as `Unknown / Unmapped`.
- Associations found in the data do not prove causal relationships.
- Differences in trip duration cannot automatically be attributed to traffic conditions without external traffic data.