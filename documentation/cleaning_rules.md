# Data Cleaning Rules

## Project Information

**Project:** NYC Yellow Taxi SQL Portfolio  
**Source Table:** `bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021`  
**Cleaned View:** `nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021`  
**Analysis Period:** January 1, 2021 – December 31, 2021  
**Unit of Analysis:** One recorded Yellow Taxi trip  

---

## Cleaning Objective

The purpose of the cleaning process was to create a reliable analytical dataset for examining trip demand, recorded transaction amounts, pickup zones, routes, payment methods, and credit-card tipping behavior.

The cleaning process was designed to:

- retain as much valid trip data as possible;
- remove records with invalid timestamps or nonpositive trip values;
- exclude extreme values that were operationally implausible;
- preserve records with missing passenger counts when the field was not required for the main analysis;
- document all assumptions used in the filtering process.

The cleaning rules are project-specific analytical assumptions. They should not be interpreted as universal rules for every NYC Taxi analysis.

---

## Data Quality Audit

The raw 2021 Yellow Taxi table contained:

| Metric | Value |
|---|---:|
| Total raw records | 30,904,297 |
| Records passing basic validation | 30,328,401 |
| Basic retained percentage | 98.14% |
| Candidate extreme outliers | 106,298 |
| Final cleaned records | 30,222,103 |
| Final retained percentage | 97.79% |

The audit identified the following issues:

| Data Quality Issue | Number of Records |
|---|---:|
| Pickup timestamp outside 2021 | 374 |
| Zero or negative trip duration | 59,496 |
| Zero or negative trip distance | 407,811 |
| Zero or negative fare amount | 152,710 |
| Zero or negative total amount | 146,951 |
| Passenger count equal to zero | 703,955 |
| Null passenger count | 1,478,695 |
| Missing pickup or drop-off location ID | 0 |

These categories overlap. A single trip may contain more than one issue, so the issue counts should not be added together to estimate the number of removed records.

---

## Rule 1: Restrict Pickups to the 2021 Analysis Period

Only trips with pickup timestamps within the 2021 calendar year were retained.

```sql
pickup_datetime >= TIMESTAMP('2021-01-01')
AND pickup_datetime < TIMESTAMP('2022-01-01')
```

### Rationale

Although the source table is labeled as a 2021 table, the audit found 374 records with pickup timestamps outside the intended analysis period. Filtering explicitly by timestamp ensures that all retained trips belong to the selected calendar year.

---

## Rule 2: Require a Positive Trip Duration

The drop-off timestamp must occur after the pickup timestamp.

```sql
dropoff_datetime > pickup_datetime
```

### Rationale

Trips with identical pickup and drop-off timestamps have zero duration. Trips with earlier drop-off timestamps have negative duration. These records cannot support valid duration, speed, or amount-per-minute calculations.

---

## Rule 3: Require a Positive Trip Distance

Only trips with a recorded distance greater than zero were retained.

```sql
trip_distance > 0
```

### Rationale

Zero or negative distances are not suitable for route, speed, or recorded-amount-per-mile analysis.

Records with extremely short but positive distances were retained as long as they passed the other cleaning rules.

---

## Rule 4: Require a Positive Fare Amount

Only trips with a metered fare greater than zero were retained.

```sql
fare_amount > 0
```

### Rationale

A zero or negative fare may represent a correction, cancellation, disputed record, incomplete transaction, or data-quality issue. These records do not represent a standard positive-fare trip for this analysis.

---

## Rule 5: Require a Positive Total Recorded Amount

Only trips with a positive `total_amount` were retained.

```sql
total_amount > 0
```

### Rationale

The project analyzes recorded transaction value. Zero or negative transaction totals cannot be meaningfully compared using average transaction value, amount per mile, or amount per minute.

---

## Rule 6: Limit Trip Duration to Three Hours

Trips with occupied-trip duration greater than 180 minutes were excluded.

```sql
trip_duration_minutes <= 180
```

### Rationale

The data distribution showed:

| Duration Metric | Value |
|---|---:|
| Median duration | 11.08 minutes |
| 95th percentile | 36.65 minutes |
| 99th percentile | 60.47 minutes |
| Maximum raw valid duration | 29,336.52 minutes |

The maximum value was operationally implausible. A three-hour threshold was selected to retain long trips while excluding extremely long records that were likely caused by timestamp or meter-recording errors.

This threshold is a project assumption rather than an official NYC TLC validity rule.

---

## Rule 7: Limit Trip Distance to 100 Miles

Trips with a recorded distance greater than 100 miles were excluded.

```sql
trip_distance <= 100
```

### Rationale

The data distribution showed:

| Distance Metric | Value |
|---|---:|
| Median distance | 1.84 miles |
| 95th percentile | 11.85 miles |
| 99th percentile | 19.68 miles |
| Maximum raw valid distance | 351,613.36 miles |

The maximum distance was physically implausible. The 100-mile threshold retains unusually long trips while removing extreme recording errors.

This threshold is a project assumption and not an official maximum taxi-trip distance.

---

## Rule 8: Limit Average Occupied-Trip Speed to 80 MPH

Average speed was calculated as:

```sql
SAFE_DIVIDE(
    trip_distance,
    trip_duration_seconds / 3600.0
)
```

Trips with an average occupied-trip speed greater than 80 miles per hour were excluded.

```sql
avg_speed_mph <= 80
```

### Rationale

The speed distribution showed:

| Speed Metric | Value |
|---|---:|
| Median speed | 10.83 MPH |
| 95th percentile | 25.40 MPH |
| 99th percentile | 36.99 MPH |
| Maximum raw valid speed | 9,446,220 MPH |

The maximum speed was impossible and resulted from inconsistent combinations of distance and duration.

The 80-MPH threshold was selected as a conservative upper bound for an average trip speed in and around New York City.

---

## Rule 9: Limit Total Recorded Amount to $1,000

Trips with a recorded total amount greater than $1,000 were excluded.

```sql
total_amount <= 1000
```

### Rationale

The transaction-value distribution showed:

| Amount Metric | Value |
|---|---:|
| 99th percentile | $75.72 |
| Maximum raw valid amount | $818,286.74 |

Only 19 records had a total recorded amount greater than $1,000. These values were treated as probable recording errors or exceptional adjustments rather than representative taxi transactions.

The $1,000 threshold is a project assumption.

---

## Candidate Outlier Counts

After basic validation, the following records exceeded the project thresholds:

| Candidate Outlier Rule | Number of Records |
|---|---:|
| Duration above 180 minutes | 57,204 |
| Distance above 100 miles | 2,743 |
| Average speed above 80 MPH | 48,965 |
| Total amount above $1,000 | 19 |
| Records exceeding at least one threshold | 106,298 |

The individual categories overlap. The `106,298` value counts unique records that exceeded one or more thresholds.

---

## Passenger Count Treatment

Records were not removed solely because `passenger_count` was zero or null.

```text
Zero passenger count: 703,955 records
Null passenger count: 1,478,695 records
```

### Rationale

Passenger count was not required for the main demand, time, zone, route, transaction-value, or tipping analyses.

Removing all records with zero or missing passenger counts would have discarded a substantial number of otherwise usable trips without materially improving the main analytical outputs.

Passenger-count fields should therefore be treated cautiously in any later passenger-level analysis.

No passenger-count values were imputed.

---

## Null Value Treatment

The audit found no null values in:

- `pickup_datetime`
- `dropoff_datetime`
- combined pickup and drop-off location IDs

Null passenger counts were retained because passenger count was not a required analytical variable.

No missing monetary, distance, time, or location values were replaced through imputation.

---

## Data Type Conversion

The original monetary and distance columns were stored as `NUMERIC`. The cleaned analytical view converted them to `FLOAT64` for convenient analytical calculations.

Converted columns include:

- `trip_distance`
- `fare_amount`
- `extra`
- `mta_tax`
- `tip_amount`
- `tolls_amount`
- `imp_surcharge`
- `airport_fee`
- `total_amount`

Example:

```sql
CAST(trip_distance AS FLOAT64) AS trip_distance
```

### Rationale

`FLOAT64` supports the calculated ratios and rounded analytical outputs used throughout the portfolio. Minor floating-point precision differences may occur, but they are not material for the descriptive analysis.

---

## Derived Time Columns

The following columns were derived from the pickup timestamp:

| Derived Column | Rule |
|---|---|
| `pickup_date` | Calendar date of pickup |
| `pickup_month` | Numeric month from 1 to 12 |
| `pickup_day_number` | BigQuery day-of-week number |
| `pickup_day_name` | Name of pickup day |
| `pickup_hour` | Pickup hour from 0 to 23 |
| `day_type` | Weekday or Weekend |

Weekend classification used:

```sql
CASE
    WHEN EXTRACT(DAYOFWEEK FROM pickup_datetime) IN (1, 7)
        THEN 'Weekend'
    ELSE 'Weekday'
END
```

BigQuery represents Sunday as `1` and Saturday as `7`.

---

## Derived Trip Metrics

### Trip Duration

```sql
TIMESTAMP_DIFF(
    dropoff_datetime,
    pickup_datetime,
    SECOND
) / 60.0
```

The resulting value is stored as `trip_duration_minutes`.

### Average Occupied-Trip Speed

```sql
SAFE_DIVIDE(
    trip_distance,
    trip_duration_seconds / 3600.0
)
```

The resulting value is stored as `avg_speed_mph`.

### Recorded Amount per Mile

```sql
SAFE_DIVIDE(
    total_amount,
    trip_distance
)
```

The resulting value is stored as `amount_per_mile`.

### Recorded Amount per Minute

```sql
SAFE_DIVIDE(
    total_amount,
    trip_duration_minutes
)
```

The resulting value is stored as `amount_per_minute`.

---

## Aggregate Ratio Rule

For group-level analysis, the project uses ratios based on aggregated totals.

Example:

```sql
SAFE_DIVIDE(
    SUM(total_amount),
    SUM(trip_distance)
)
```

This approach was used instead of:

```sql
AVG(
    total_amount / trip_distance
)
```

### Rationale

Averaging individual ratios can give excessive weight to trips with very small distances or durations. Dividing the aggregated numerator by the aggregated denominator provides a more representative group-level rate.

---

## Taxi Zone Reference Deduplication

The taxi zone reference table contained duplicate rows for:

| Zone ID | Number of Rows |
|---|---:|
| `103` | 3 |
| `56` | 2 |

The duplicated rows had the same `zone_name` and `borough`.

The reference table was reduced to one row per `zone_id` before joining:

```sql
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
```

### Rationale

Joining directly to a duplicated dimension table increased the number of trip records from 30,222,103 to 30,224,805.

Deduplicating the zone reference prevented one-to-many matches and preserved the correct trip count.

`ANY_VALUE()` was acceptable because the duplicated zone IDs had consistent zone names and boroughs.

---

## Unmatched Taxi Zones

After deduplicating the taxi zone reference table, the pickup-zone join produced:

| Metric | Value |
|---|---:|
| Total cleaned trips | 30,222,103 |
| Matched pickup zones | 29,943,473 |
| Unmatched pickup zones | 278,630 |
| Match percentage | 99.08% |

The main unmatched pickup location IDs were:

| Pickup Location ID | Total Trips |
|---|---:|
| `264` | 210,487 |
| `265` | 67,789 |
| `57` | 339 |
| `105` | 15 |

Unmatched IDs were classified as:

```text
Unknown / Unmapped
```

They were not silently removed from audit calculations.

For ranked named-zone analyses, unmatched locations were excluded because no valid zone name or borough was available.

---

## Route Analysis Rules

Route analysis required both pickup and drop-off IDs to match the deduplicated taxi zone reference table.

```sql
INNER JOIN unique_zones AS pickup_zone
INNER JOIN unique_zones AS dropoff_zone
```

### High-Volume Route Threshold

Efficiency rankings included only routes with at least 10,000 trips.

```sql
total_trips >= 10000
```

### Inter-Zone Efficiency Analysis

Trips where pickup and drop-off occurred in the same taxi zone were excluded from the final inter-zone efficiency ranking.

```sql
pickup_location_id != dropoff_location_id
```

### Rationale

Very low-volume routes can produce unstable averages. Same-zone trips are also often extremely short, causing recorded amount per minute to become disproportionately high.

The 10,000-trip minimum is a project assumption selected to balance volume reliability and route coverage.

---

## Zone Efficiency Threshold

Pickup-zone efficiency rankings included only zones with at least 100,000 trips.

```sql
total_trips >= 100000
```

### Rationale

This threshold prevented zones with very small numbers of trips from appearing at the top of efficiency rankings due to unstable or unusual values.

The threshold is a project assumption, not an industry standard.

---

## Payment Method Treatment

Payment codes were mapped as follows:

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

Whitespace was removed before mapping:

```sql
TRIM(payment_type)
```

---

## Tip Analysis Rules

Tip analysis was restricted to credit-card trips.

```sql
TRIM(payment_type) = '1'
```

### Rationale

Credit-card tips are recorded automatically in the `tip_amount` field. Cash tips may not be fully recorded.

Comparing recorded credit-card tips directly with recorded cash tips would therefore create a measurement bias.

### Positive Tip Definition

A positive-tip trip was defined as:

```sql
tip_amount > 0
```

### Tip-to-Fare Ratio

The aggregate tip-to-fare percentage was calculated as:

```sql
SAFE_DIVIDE(
    SUM(tip_amount),
    SUM(fare_amount)
) * 100
```

This is an aggregate ratio. It is not the average of individual passenger tip percentages.

---

## Distance Bands for Tip Analysis

Credit-card trips were divided into the following distance groups:

| Distance Band | Rule |
|---|---|
| Under 1 mile | `trip_distance < 1` |
| 1 to under 3 miles | `trip_distance >= 1 AND trip_distance < 3` |
| 3 to under 5 miles | `trip_distance >= 3 AND trip_distance < 5` |
| 5 to under 10 miles | `trip_distance >= 5 AND trip_distance < 10` |
| 10 to under 20 miles | `trip_distance >= 10 AND trip_distance < 20` |
| 20 miles or more | `trip_distance >= 20` |

These bands were selected to compare short urban trips, medium-distance trips, and longer airport or interborough trips.

---

## Records Not Removed

The cleaning process intentionally retained:

- records with zero passenger count;
- records with null passenger count;
- short but positive trips;
- long trips that remained within the established thresholds;
- unusual payment categories when their monetary and trip fields passed the cleaning rules;
- unmatched location IDs for audit and non-zone-specific analysis.

---

## Records Removed

A trip was excluded from the cleaned analytical view when at least one of the following conditions was true:

- pickup occurred outside 2021;
- drop-off was not later than pickup;
- trip distance was zero or negative;
- fare amount was zero or negative;
- total recorded amount was zero or negative;
- trip duration exceeded 180 minutes;
- trip distance exceeded 100 miles;
- average occupied-trip speed exceeded 80 MPH;
- total recorded amount exceeded $1,000.

---

## Final Validation Results

The cleaned analytical view produced:

| Validation Metric | Result |
|---|---:|
| Final cleaned records | 30,222,103 |
| Earliest pickup | 2021-01-01 00:00:04 UTC |
| Latest pickup | 2021-12-31 23:59:51 UTC |
| Minimum trip distance | 0.01 miles |
| Maximum trip distance | 99.96 miles |
| Maximum trip duration | 180.00 minutes |
| Maximum average speed | 80.00 MPH |
| Maximum total recorded amount | $988.35 |

These results confirm that the final view follows the documented cleaning rules.

---

## Reproducibility

The cleaning process is implemented in:

```text
sql/03_create_cleaned_view.sql
```

The cleaned view is validated in:

```text
sql/04_validate_cleaned_view.sql
```

The original quality checks and outlier analysis are documented in:

```text
sql/02_data_quality_audit.sql
```