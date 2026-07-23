# Project Limitations

## Project Information

**Project:** NYC Yellow Taxi SQL Portfolio  
**Analysis Period:** January 1, 2021 – December 31, 2021  
**Platform:** Google BigQuery  
**SQL Dialect:** GoogleSQL  
**Unit of Analysis:** One recorded Yellow Taxi trip  

---

## Purpose of This Document

This document explains the analytical limitations, assumptions, and interpretation boundaries of the NYC Yellow Taxi SQL Portfolio.

The analysis is descriptive. It identifies patterns and associations in recorded Yellow Taxi trips but does not establish causal relationships or measure actual driver profitability.

The findings should therefore be interpreted as evidence about recorded trip activity, not as complete representations of taxi operations, passenger behavior, or driver earnings.

---

## 1. Analysis Is Limited to Yellow Taxi Trips

The project analyzes only NYC Yellow Taxi records.

The analysis does not include:

- Green Taxi trips;
- For-Hire Vehicle trips;
- High-volume For-Hire Vehicle trips;
- app-based ride-hailing services;
- public transportation;
- private vehicles;
- walking or cycling trips.

### Implication

The findings describe Yellow Taxi activity only. They should not be generalized to the entire New York City transportation market.

A zone with low Yellow Taxi activity may still have high demand for other transportation services.

---

## 2. The Analysis Covers Only 2021

The selected dataset covers January 1 through December 31, 2021.

### Implication

The results may reflect conditions specific to that year. Demand patterns, payment behavior, trip values, airport activity, and travel habits may differ in other years.

The project does not test whether the observed patterns remained stable before or after 2021.

Monthly growth within the year should not automatically be interpreted as a permanent long-term trend.

---

## 3. The Dataset Contains Recorded Trips, Not All Potential Demand

The dataset includes trips that were recorded and submitted to the NYC Taxi and Limousine Commission data system.

It does not directly measure:

- passengers who attempted but failed to find a taxi;
- passengers who selected another transportation service;
- unmet demand;
- cancelled requests that did not become valid trips;
- the number of taxis available at each location;
- potential trips that never occurred.

### Implication

`total_trips` measures completed or recorded trip activity, not total market demand.

A high number of trips may reflect strong demand, high taxi availability, or both. The dataset alone cannot separate those effects.

---

## 4. Recorded Transaction Amount Is Not Driver Profit

The project uses `total_amount` as the recorded transaction value.

This value may include:

- metered fare;
- tips;
- tolls;
- taxes;
- airport fees;
- improvement surcharges;
- other recorded charges.

The analysis does not include:

- fuel costs;
- vehicle rental or financing costs;
- maintenance costs;
- insurance;
- licensing costs;
- platform or fleet fees;
- driver compensation arrangements;
- taxes paid by drivers;
- unpaid working time.

### Implication

Metrics such as:

- `total_recorded_amount`;
- `avg_recorded_amount_per_trip`;
- `recorded_amount_per_mile`;
- `recorded_amount_per_minute`;

must not be described as profit, net income, or actual driver earnings.

The correct interpretation is recorded transaction value during completed trips.

---

## 5. Per-Minute Metrics Include Only Occupied-Trip Time

Trip duration is calculated between the recorded pickup and drop-off timestamps.

The analysis does not include:

- time spent waiting for a passenger;
- time spent driving toward a pickup location;
- time spent returning from a destination;
- empty vehicle travel;
- airport queue time;
- breaks;
- shift preparation;
- refueling or vehicle charging;
- vehicle cleaning.

### Implication

`recorded_amount_per_minute` measures transaction value per occupied-trip minute only.

It is not equivalent to:

- recorded amount per working minute;
- driver income per hour;
- fleet productivity per shift;
- complete vehicle utilization.

A route with a high amount per occupied minute may still be operationally inefficient if it requires long waiting or empty travel.

---

## 6. Per-Mile Metrics Do Not Include Empty Travel

`recorded_amount_per_mile` uses the passenger trip distance recorded by the meter.

It does not include miles driven:

- before pickup;
- after drop-off;
- while searching for passengers;
- while returning from airports or remote destinations;
- during repositioning between taxi zones.

### Implication

The metric describes transaction value per occupied mile, not total vehicle miles.

Airport trips may appear attractive based on occupied distance while still requiring substantial unoccupied travel.

---

## 7. Taxi Zone Analysis Uses Pickup and Drop-Off Zone IDs

Taxi zones represent geographic areas rather than exact addresses.

A trip may start and end in the same zone while still covering a valid distance.

### Implication

Same-zone trips should not automatically be classified as duplicate or invalid records.

Zone-level analysis also hides variation within each zone. Two pickups inside the same taxi zone may occur in locations with very different demand conditions.

---

## 8. Some Location IDs Could Not Be Mapped

After deduplicating the taxi zone reference table, the pickup-zone join produced:

| Metric | Value |
|---|---:|
| Total cleaned trips | 30,222,103 |
| Trips matched to a pickup zone | 29,943,473 |
| Unmatched pickup-zone records | 278,630 |
| Match rate | 99.08% |

The main unmatched pickup location IDs were:

| Pickup Location ID | Total Trips |
|---|---:|
| `264` | 210,487 |
| `265` | 67,789 |
| `57` | 339 |
| `105` | 15 |

### Implication

Approximately 0.92% of cleaned trips could not be assigned to a named pickup zone using the available reference table.

These records were retained for analyses that did not require named locations but were excluded from rankings that required valid zone names.

Zone-level totals therefore do not represent every cleaned trip.

---

## 9. The Taxi Zone Reference Table Contained Duplicates

The taxi zone reference table contained repeated records for zone IDs `103` and `56`.

The duplicate rows had consistent zone names and boroughs, so the table was reduced to one row per `zone_id` before joining.

### Implication

The project assumes that selecting one consistent name and borough for each duplicated ID is appropriate.

A different dataset version or reference source could produce different mapping behavior.

---

## 10. Cleaning Thresholds Are Analytical Assumptions

The cleaned view excludes trips with:

- duration above 180 minutes;
- distance above 100 miles;
- average speed above 80 MPH;
- total recorded amount above $1,000.

These limits were informed by the observed distributions and extreme values, but they are not universal NYC Taxi validity standards.

### Implication

Some legitimate but unusual trips may have been excluded.

Conversely, some erroneous records may remain if they fall within the selected thresholds.

The results may change slightly under alternative cleaning rules.

A sensitivity analysis using different thresholds could be conducted in a future version of the project.

---

## 11. The Cleaning Process Does Not Guarantee Perfect Data

The cleaned analytical view retains 30,222,103 records, or approximately 97.79% of the raw data.

Passing the cleaning rules does not prove that every retained record is accurate.

Potential remaining issues may include:

- inaccurate but plausible distances;
- incorrect fare values within the permitted range;
- incorrect location IDs that still match a valid zone;
- timestamp errors that produce plausible durations;
- incorrectly assigned payment codes;
- duplicated trip records not identified by a unique trip ID.

### Implication

The cleaning process improves analytical reliability but does not establish that the dataset is error-free.

---

## 12. No Unique Trip Identifier Was Available

The source table used in this project does not provide a clearly defined unique trip identifier in the selected columns.

### Implication

The analysis does not perform exact duplicate detection based on a guaranteed primary key.

Two rows with similar timestamps, locations, distances, and amounts may represent either:

- separate legitimate trips; or
- duplicated records.

Without a reliable unique identifier, removing apparent duplicates could incorrectly delete valid trips.

---

## 13. Passenger Count Is Incomplete

The raw dataset contained:

- 703,955 records with `passenger_count = 0`;
- 1,478,695 records with a null passenger count.

These records were retained because passenger count was not required for the primary analyses.

### Implication

The project should not be used to draw strong conclusions about:

- vehicle occupancy;
- passenger demand per trip;
- group travel;
- per-passenger transaction values.

A separate passenger analysis would require additional validation and potentially different cleaning rules.

---

## 14. Tip Analysis Is Restricted to Credit-Card Trips

Credit-card tips are recorded automatically in `tip_amount`, while cash tips may not be fully captured.

The tip analysis therefore uses only trips with:

```sql
TRIM(payment_type) = '1'
```

### Implication

The results describe recorded credit-card tipping behavior only.

The analysis does not support claims that:

- cash passengers do not tip;
- card passengers are more generous than cash passengers;
- the recorded tip rate represents all Yellow Taxi passengers.

Comparing recorded card tips directly with recorded cash tips would produce measurement bias.

---

## 15. Tip-to-Fare Percentage Is an Aggregate Ratio

The project calculates:

```sql
SUM(tip_amount) / SUM(fare_amount)
```

It does not calculate the arithmetic mean of every passenger's individual tip percentage.

### Implication

The reported `tip_to_fare_percentage` describes the aggregate relationship between total recorded tips and total metered fare.

It should not be interpreted as the exact percentage chosen by an average passenger.

The ratio may also be affected by:

- fare structure;
- minimum fare levels;
- airport fares;
- tolls;
- surcharges;
- payment interface suggestions;
- rounding behavior.

---

## 16. Short Trips Can Produce High Per-Minute and Per-Mile Ratios

Trips with short durations or distances can produce large ratios because the denominator is small.

For example, a base fare divided by a trip lasting only a few minutes can produce a high recorded amount per minute.

### Implication

A high ratio does not necessarily indicate a superior operational opportunity.

For that reason:

- zone efficiency rankings required at least 100,000 trips;
- route efficiency rankings required at least 10,000 trips;
- the final inter-zone route ranking excluded routes with identical pickup and drop-off zone IDs.

These filters reduce instability but do not completely eliminate denominator effects.

---

## 17. Minimum-Volume Thresholds Are Project Assumptions

The analysis used:

```text
100,000 trips for high-volume pickup-zone efficiency rankings
10,000 trips for high-volume route efficiency rankings
```

### Implication

Different thresholds may produce different rankings.

The selected limits improve reliability by excluding very small groups, but they also remove potentially interesting low-volume zones and routes.

These thresholds are analytical design choices rather than official transportation standards.

---

## 18. Monthly Comparisons Are Descriptive

The project calculates month-over-month changes using `LAG()`.

Monthly trip totals can be affected by:

- the number of calendar days;
- weekends and weekdays;
- holidays;
- weather;
- public events;
- transportation restrictions;
- changes in taxi supply;
- changes in passenger behavior.

The project partially controls for the number of days by calculating average daily trips.

### Implication

Month-over-month changes should not automatically be attributed to a single cause.

The dataset shows when activity changed but does not independently explain why it changed.

---

## 19. Weekday and Weekend Comparisons Do Not Control for Other Variables

The project compares average weekday and weekend activity.

However, weekday and weekend trips may differ in:

- time of day;
- pickup location;
- destination;
- airport activity;
- passenger purpose;
- traffic conditions;
- trip distance.

### Implication

Differences between weekdays and weekends are descriptive associations.

The analysis does not isolate the independent causal effect of day type.

A more advanced analysis would control for hour, zone, route, distance, and other relevant variables.

---

## 20. Traffic Conditions Are Not Directly Observed

The dataset contains timestamps, distance, and duration, allowing average trip speed to be estimated.

However, it does not directly contain:

- road traffic levels;
- congestion index;
- accidents;
- road closures;
- weather;
- construction activity;
- traffic signal delays.

### Implication

Shorter weekend durations or lower weekday speeds may be consistent with traffic differences, but the dataset alone cannot prove that congestion caused those patterns.

External traffic data would be needed for causal or explanatory analysis.

---

## 21. Weather and Public Events Are Not Included

The project does not join the taxi data with:

- weather records;
- holiday calendars;
- concerts;
- sporting events;
- airport disruptions;
- transit outages;
- major public events.

### Implication

Unusual demand spikes or declines cannot be confidently attributed to weather, holidays, or events.

These variables may act as confounders in monthly, daily, hourly, and location-based comparisons.

---

## 22. Supply-Side Information Is Missing

The dataset does not provide complete information about:

- number of active taxis per hour;
- number of available drivers;
- fleet size by zone;
- vehicle utilization;
- driver shift schedules;
- taxi availability before each trip.

### Implication

A higher trip count may result from:

- higher passenger demand;
- more available taxis;
- improved matching between passengers and taxis;
- a combination of these factors.

The analysis cannot isolate demand from supply.

---

## 23. Airport Operations Are Incompletely Represented

Airport pickup zones generated high recorded transaction values and high recorded amount per occupied-trip minute.

However, the dataset does not measure:

- queue waiting time;
- airport holding-lot duration;
- access restrictions;
- empty return trips;
- airport-specific operating requirements;
- probability of obtaining a return passenger.

### Implication

Airport zones should not automatically be described as the most profitable locations for drivers.

The analysis only demonstrates that completed airport-origin trips recorded high transaction values.

---

## 24. Route Direction Can Produce Different Results

A route from Zone A to Zone B may have different characteristics from the reverse route.

Differences may involve:

- trip volume;
- distance;
- traffic;
- fare structure;
- time of day;
- passenger demand.

### Implication

Routes are treated as directional pairs:

```text
Pickup Zone → Drop-Off Zone
```

Results for one direction should not automatically be generalized to the reverse direction.

---

## 25. Borough-Level Conclusions Require Caution

Many high-volume zones in the results are located in Manhattan.

However, this does not necessarily mean Manhattan has the highest total transportation demand.

Yellow Taxi service patterns, regulatory conditions, passenger preferences, and competition from other transportation modes may differ by borough.

### Implication

The findings support the conclusion that recorded Yellow Taxi activity was concentrated in Manhattan, not that all transportation demand was concentrated there.

---

## 26. Statistical Significance Was Not Tested

The project is primarily a descriptive SQL analysis.

It does not perform:

- hypothesis tests;
- confidence intervals;
- regression analysis;
- causal inference;
- experimental design.

### Implication

Differences between groups may be numerically visible but not necessarily important in practical terms.

Because the dataset is extremely large, even very small differences could be statistically significant while having limited operational relevance.

Interpretation therefore emphasizes effect size and practical magnitude rather than statistical significance.

---

## 27. No Predictive Model Was Developed

The project does not forecast:

- future trip demand;
- transaction values;
- tip behavior;
- route performance;
- taxi availability.

### Implication

The findings describe historical patterns only.

They should not be treated as guaranteed predictions of future taxi activity.

---

## 28. No Causal Claims Should Be Made

The analysis identifies associations such as:

- differences between weekday and weekend trips;
- changes in demand by hour;
- relationships between trip distance and tip amount;
- differences between airport and Manhattan zones.

### Implication

The project does not prove that one variable caused another.

Examples of unsupported causal statements include:

- longer trips cause lower tip percentages;
- weekends cause shorter trip durations;
- airport pickups cause higher driver income;
- certain hours cause passengers to tip more.

The correct language is:

- associated with;
- observed alongside;
- higher or lower in the recorded data;
- consistent with a possible explanation.

---

## 29. BigQuery View Performance and Cost

The cleaned dataset is implemented as a BigQuery view.

A standard view stores SQL logic rather than a separate copy of the data.

### Implication

Queries against the view may continue to scan the underlying public dataset.

Repeated queries can process substantial amounts of data.

For a production workflow, possible improvements include:

- creating partitioned analytical tables;
- materializing frequently used summaries;
- clustering by date or location;
- scheduling transformation jobs;
- monitoring query bytes and cost.

The current design prioritizes transparency and reproducibility for a portfolio project.

---

## 30. Results May Change if the Public Dataset Is Updated

The project queries a publicly maintained dataset.

Future corrections, schema changes, reference-table updates, or record revisions may affect query results.

### Implication

Re-running the same SQL at a later time could produce slightly different results if the underlying public data changes.

For strict reproducibility, a production project could store a dated snapshot of the required source data.

---

## 31. CSV Files Contain Aggregated Results Only

The repository includes small CSV result files rather than the complete raw or cleaned dataset.

### Implication

Users can review key outputs without downloading tens of millions of records.

However, the CSV files alone are insufficient to reproduce the complete analysis. Full reproduction requires:

- access to Google BigQuery;
- access to the public NYC Taxi dataset;
- execution of the SQL files in the documented order.

---

## 32. Interpretation of Key Findings

The following conclusions are supported by the analysis:

- recorded Yellow Taxi activity increased during much of 2021;
- November had the highest monthly trip volume;
- weekday demand peaked later than weekend demand;
- Manhattan zones dominated high-volume pickup rankings;
- airport pickups generated high recorded transaction values;
- short local routes dominated trip-volume rankings;
- credit cards were the most common recorded payment method;
- nominal credit-card tips increased with trip distance;
- aggregate tip-to-fare percentage decreased across longer distance bands.

The following conclusions are not supported:

- airport trips were the most profitable for drivers;
- longer trips caused lower tipping generosity;
- weekday traffic caused longer trip durations;
- credit-card passengers tipped more than cash passengers;
- observed 2021 patterns will continue in future years;
- trip volume directly measures all passenger demand.

---

## Future Improvements

A future version of the project could include:

- multiple years of Yellow Taxi data;
- Green Taxi and For-Hire Vehicle comparisons;
- weather data;
- holiday and event calendars;
- external traffic or congestion data;
- airport queue and taxi availability information;
- sensitivity tests for cleaning thresholds;
- exact duplicate detection if a reliable trip identifier becomes available;
- partitioned and clustered BigQuery tables;
- statistical modeling;
- demand forecasting;
- interactive dashboard development;
- geographic visualizations using `zone_geom`.

---

## Final Interpretation Boundary

This project demonstrates the use of SQL to transform a large public transportation dataset into structured descriptive insights.

Its strongest use is to answer:

- what patterns occurred;
- when they occurred;
- where recorded activity was concentrated;
- how trip groups differed in recorded metrics.

It should not be used alone to answer:

- why the patterns occurred;
- whether one factor caused another;
- how much profit drivers earned;
- what will happen in the future;
- which operating strategy guarantees the highest return.