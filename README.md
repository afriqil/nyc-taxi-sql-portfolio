# NYC Yellow Taxi SQL Analysis

## Project Overview

This project analyzes more than 30 million NYC Yellow Taxi trip records using Google BigQuery and GoogleSQL.

The analysis focuses on trip demand, monthly and hourly patterns, pickup zones, frequently traveled routes, recorded transaction values, payment methods, and credit-card tipping behavior.

The purpose of this project is to demonstrate how SQL can be used to:

- inspect a large public dataset;
- identify data-quality problems;
- create a cleaned analytical view;
- analyze temporal and geographic patterns;
- calculate operational metrics;
- generate business-oriented insights;
- document assumptions and analytical limitations.

---

## Business Problem

High trip volume does not necessarily indicate the highest transaction value or the most efficient trip activity.

Trip performance can vary depending on:

- pickup time;
- day type;
- pickup zone;
- destination;
- distance;
- duration;
- payment method;
- recorded tip behavior.

The main analytical question is:

> At what times, locations, and routes did NYC Yellow Taxi trips record the highest demand and transaction values during 2021?

---

## Business Questions

This project answers the following questions:

1. How did Yellow Taxi trip activity change throughout 2021?
2. Which month recorded the highest trip demand?
3. How did weekday and weekend demand differ?
4. At what hours did weekday and weekend demand peak?
5. Which pickup zones recorded the highest trip volume?
6. Which pickup zones generated the highest recorded transaction value?
7. Which pickup-to-drop-off routes were used most frequently?
8. Which routes generated the highest total recorded amount?
9. What payment methods were used most frequently?
10. How did recorded credit-card tipping behavior vary by trip distance and time?

---

## Dataset

### Primary Trip Table

```text
bigquery-public-data.new_york_taxi_trips.tlc_yellow_trips_2021
```

### Taxi Zone Reference Table

```text
bigquery-public-data.new_york_taxi_trips.taxi_zone_geom
```

### Analysis Period

```text
January 1, 2021 – December 31, 2021
```

### Unit of Analysis

```text
One recorded NYC Yellow Taxi trip
```

---

## Tools

- Google BigQuery
- GoogleSQL
- Microsoft Excel
- GitHub
- Markdown

SQL was used for all data preparation and analysis. Excel was used only to visualize aggregated query results.

---

## Project Workflow

```text
Business Understanding
        ↓
Data Understanding
        ↓
Data Quality Audit
        ↓
Outlier Analysis
        ↓
Cleaned BigQuery View
        ↓
Monthly and Hourly Analysis
        ↓
Zone and Route Analysis
        ↓
Payment and Tip Analysis
        ↓
CSV Result Exports
        ↓
Excel Visualizations
        ↓
GitHub Documentation
```

---

## Data Cleaning Summary

The raw table contained:

```text
30,904,297 trip records
```

After basic validation:

```text
30,328,401 records remained
98.14% basic retention rate
```

After applying the final outlier rules:

```text
30,222,103 records remained
97.79% final retention rate
```

The cleaned view excludes trips with:

- pickup timestamps outside 2021;
- zero or negative duration;
- zero or negative distance;
- zero or negative fare;
- zero or negative total recorded amount;
- duration above 180 minutes;
- distance above 100 miles;
- average occupied-trip speed above 80 MPH;
- total recorded amount above $1,000.

Records with zero or null passenger counts were retained because passenger count was not required for the main analyses.

The complete cleaning methodology is available in:

```text
documentation/cleaning_rules.md
```

---

## Cleaned Analytical View

The project created the following BigQuery view:

```text
nyc-taxi-sql-portfolio.nyc_taxi_analysis.cleaned_yellow_trips_2021
```

The view includes derived fields such as:

- trip duration in minutes;
- average occupied-trip speed;
- pickup date;
- pickup month;
- pickup day;
- pickup hour;
- weekday or weekend classification;
- recorded amount per mile;
- recorded amount per minute.

---

## Overall Project KPIs

| Metric | Result |
|---|---:|
| Cleaned trips | 30,222,103 |
| Active days | 365 |
| Average daily trips | 82,800.28 |
| Total recorded amount | $594,185,447.48 |
| Average recorded amount per trip | $19.66 |
| Average trip distance | 3.23 miles |
| Average trip duration | 14.23 minutes |
| Recorded amount per occupied mile | $6.10 |
| Recorded amount per occupied minute | $1.38 |

`Total recorded amount` is not equivalent to driver profit. It may include fares, tips, tolls, taxes, fees, and surcharges.

---

## Key Findings

### 1. Monthly Trip Activity Increased During Most of 2021

Trip activity increased from approximately 1.33 million trips in January to a peak of 3.41 million trips in November.

November recorded:

- 3,411,733 trips;
- 113,724 average trips per day;
- $70.66 million in recorded transaction value;
- $20.71 average recorded amount per trip.

December declined from the November peak but remained substantially higher than the beginning of the year.

![Monthly Yellow Taxi Trip Volume](images/01_monthly_trip_trend.png)

---

### 2. Weekday and Weekend Demand Followed Different Hourly Patterns

Weekday demand reached its highest level at:

```text
18:00
```

At this hour, weekday trips averaged:

```text
6,328 trips per day
```

Weekend demand reached its highest level at:

```text
15:00
```

At this hour, weekend trips averaged:

```text
5,071 trips per day
```

Weekend activity was relatively stronger during early-morning hours, while weekday activity was stronger during most daytime and evening periods.

![Average Hourly Taxi Demand](images/02_hourly_demand_weekday_weekend.png)

---

### 3. The Highest-Volume Pickup Zone Was Different From the Highest-Value Zone

Upper East Side South recorded the highest pickup volume:

| Metric | Result |
|---|---:|
| Total trips | 1,535,600 |
| Total recorded amount | $23.18 million |
| Average amount per trip | $15.09 |
| Average distance | 1.87 miles |
| Average duration | 10.83 minutes |

JFK Airport recorded the highest total transaction value:

| Metric | Result |
|---|---:|
| Total trips | 991,084 |
| Total recorded amount | $58.20 million |
| Average amount per trip | $58.72 |
| Average distance | 15.85 miles |
| Average duration | 37.53 minutes |

This shows that a location can generate high activity through either:

- a large number of relatively short trips; or
- fewer trips with much higher transaction values.

![Top Pickup Zones](images/03_top_pickup_zones.png)

---

### 4. Short Manhattan Routes Dominated Trip Volume

The most frequently traveled route was:

```text
Upper East Side South → Upper East Side North
```

It recorded:

| Metric | Result |
|---|---:|
| Total trips | 224,721 |
| Total recorded amount | $2.66 million |
| Average amount per trip | $11.81 |
| Average distance | 1.09 miles |
| Average duration | 6.85 minutes |

This route also produced the highest total recorded amount among individual pickup-to-drop-off route combinations.

High route-level transaction totals were therefore not limited to expensive airport trips. Extremely high trip volume could compensate for lower transaction value per trip.

---

### 5. Credit Cards Were the Dominant Payment Method

Credit-card transactions accounted for:

```text
73.42% of cleaned trips
```

The payment distribution was:

| Payment Method | Trip Share |
|---|---:|
| Credit Card | 73.42% |
| Cash | 21.55% |
| Flex Fare | 4.60% |
| No Charge | 0.30% |
| Dispute | 0.13% |

Tip analysis was restricted to credit-card transactions because cash tips may not be fully captured in the dataset.

---

### 6. Recorded Tip Amount Increased With Distance, but the Relative Tip Rate Declined

Among credit-card trips:

| Distance Band | Average Tip | Tip-to-Fare Ratio |
|---|---:|---:|
| Under 1 mile | $1.78 | 32.17% |
| 1 to under 3 miles | $2.40 | 25.87% |
| 3 to under 5 miles | $3.52 | 22.33% |
| 5 to under 10 miles | $5.24 | 21.54% |
| 10 to under 20 miles | $9.13 | 20.35% |
| 20 miles or more | $11.28 | 17.24% |

The nominal tip increased as trips became longer and more expensive. However, the aggregate tip-to-fare ratio declined.

This does not prove that long-distance passengers were less generous. Short trips have smaller fare denominators, and fare structures, airport charges, tolls, and suggested tip interfaces may influence the ratio.

![Credit-Card Tip Patterns](images/04_tip_by_distance_band.png)

---

## Credit-Card Tip Summary

| Metric | Result |
|---|---:|
| Total credit-card trips | 22,190,524 |
| Trips with positive recorded tips | 96.43% |
| Average recorded tip | $3.07 |
| Median recorded tip | $2.45 |
| Aggregate tip-to-fare ratio | 23.83% |

These results describe recorded credit-card tipping behavior only. They should not be generalized to cash tips.

---

## SQL Techniques Demonstrated

This project uses:

- Common Table Expressions;
- aggregate functions;
- conditional aggregation;
- `CASE` expressions;
- timestamp and date functions;
- `SAFE_DIVIDE`;
- `APPROX_QUANTILES`;
- window functions;
- `LAG`;
- `ROW_NUMBER`;
- month-over-month calculations;
- dimension-table joins;
- duplicate-dimension detection;
- dimension deduplication;
- data-quality auditing;
- outlier filtering;
- analytical views;
- volume thresholds;
- inter-zone route filtering.

---

## Repository Structure

```text
nyc-taxi-sql-portfolio/
│
├── README.md
│
├── sql/
│   ├── 01_data_understanding.sql
│   ├── 02_data_quality_audit.sql
│   ├── 03_create_cleaned_view.sql
│   ├── 04_validate_cleaned_view.sql
│   ├── 05_monthly_analysis.sql
│   ├── 06_daily_hourly_demand_analysis.sql
│   ├── 07_zone_analysis.sql
│   ├── 08_route_analysis.sql
│   ├── 09_payment_tip_analysis.sql
│   └── 10_executive_summary_queries.sql
│
├── results/
│   ├── 01_overall_kpis.csv
│   ├── 02_monthly_analysis.csv
│   ├── 03_hourly_demand_by_day_type.csv
│   ├── 04_pickup_zone_analysis.csv
│   ├── 05_route_analysis.csv
│   ├── 06_payment_method_distribution.csv
│   └── 07_tip_by_distance_band.csv
│
├── documentation/
│   ├── data_dictionary.md
│   ├── cleaning_rules.md
│   └── limitations.md
│
└── images/
    ├── 01_monthly_trip_trend.png
    ├── 02_hourly_demand_weekday_weekend.png
    ├── 03_top_pickup_zones.png
    └── 04_tip_by_distance_band.png
```

---

## How to Reproduce the Analysis

1. Open Google BigQuery.
2. Create a dataset named:

```text
nyc_taxi_analysis
```

3. Run the SQL files in numerical order.
4. Create the cleaned analytical view using:

```text
sql/03_create_cleaned_view.sql
```

5. Validate the view using:

```text
sql/04_validate_cleaned_view.sql
```

6. Run the remaining analytical SQL files.
7. Export the aggregated results to CSV.
8. Use the CSV result files to reproduce the visualizations.

The complete raw dataset should not be downloaded or uploaded to GitHub.

---

## Interpretation Limitations

The project is descriptive and does not establish causality.

The analysis does not directly measure:

- driver profit;
- total driver working time;
- passenger waiting time;
- empty vehicle travel;
- taxi availability;
- fuel or maintenance costs;
- airport queue time;
- weather;
- congestion;
- holidays;
- public events;
- unmet passenger demand.

The complete limitations are documented in:

```text
documentation/limitations.md
```

## Operational Considerations

The following considerations are based on observed trip patterns and should
not be interpreted as definitive operational or profitability conclusions.

### 1. Review coverage around weekday and weekend peak hours

Weekday demand peaked at 6 PM, while weekend demand peaked earlier at 3 PM.
Vehicle positioning and dispatch coverage could therefore be reviewed around
5–7 PM on weekdays and 2–4 PM on weekends.

This recommendation is limited by the absence of taxi-supply and
driver-availability data.

### 2. Monitor high-volume Manhattan pickup zones

Upper East Side South recorded the highest pickup volume, followed by Upper
East Side North. These zones may warrant closer monitoring of service coverage
and vehicle positioning, particularly during peak periods.

High trip volume alone does not demonstrate insufficient vehicle supply.

### 3. Evaluate airport operations separately

JFK Airport recorded the highest total transaction value among pickup zones.
Airport trips may therefore require separate analysis of queue time, tolls,
empty return trips, and vehicle availability.

Total recorded amount should not be interpreted as profit because operating
costs and unoccupied time are unavailable.

### 4. Review high-frequency Manhattan routes

Upper East Side South to Upper East Side North was the highest-volume route.
Short, high-frequency routes may be useful for evaluating recurring passenger
movement and occupied-trip turnover.

Actual operational efficiency cannot be determined without waiting-time,
empty-travel, traffic, and operating-cost data.


---

## Conclusion

The analysis demonstrates that trip volume, transaction value, and occupied-trip efficiency provide different perspectives on Yellow Taxi activity.

High-volume Manhattan zones generated large numbers of short local trips, while airport zones generated fewer but substantially higher-value trips. Weekday and weekend demand followed different hourly patterns, and recorded credit-card tip amounts increased with trip distance even though the relative tip-to-fare ratio declined.

Most importantly, the project shows that operational conclusions should not be based on one metric alone. Trip volume, transaction value, duration, distance, and data limitations must be considered together.