# IT Incident SLA Breach Analysis

SQL Server and Power BI analysis of a real ServiceNow incident log: where an IT service desk misses its SLA targets, and where ticket time is actually spent.

![Dashboard overview](images/dashboard_overview.jpg)

## Business problem

IT service teams pay SLA penalties and lose engineer time on tickets that bounce between teams or sit in a queue. This project asks:

- Which priorities, categories and assignment groups account for the most SLA breaches?
- Does reassigning a ticket between teams make a breach more likely?
- Where is time lost: waiting in the queue, active work, or waiting on someone else?

## Key findings

| Finding | Number |
|---|---|
| Overall SLA breach rate | **36.6%** (9,115 of 24,918 incidents) |
| Breach rate, ticket never reassigned | 21.6% |
| Breach rate, reassigned 1-2 times | 47.5% |
| Breach rate, reassigned 3+ times | **75.0%** (average resolution 429 hours, against 95 hours for never reassigned) |
| Tickets reassigned 3+ times | 11% of incidents, 23% of all breaches |
| Critical and High priority breach rate | 98.1% and 99.5% (only 7% of all breaches) |
| Moderate priority | 94% of incidents, 91% of all breaches |
| Share of ticket hours spent in the New (queue) state | **26.4%** (about 43.5 hours per incident) |
| Share of ticket hours spent waiting on user, vendor or other team | 39% |
| Share of ticket hours spent on active work | 34% |
| Incidents with no assignment group | 2,157 (8.7%), breach rate 51.4% |

## Recommendations

1. **Reduce handoffs.** Review routing rules for the highest-breach categories (Category 46 alone has 1,254 breaches at a 51.6% rate) so tickets reach the right team first time.
2. **Set a pickup target for New tickets.** Queue time needs neither the customer nor a vendor, so it is the most controllable delay.
3. **Make assignment group mandatory when a ticket is created.** Unassigned tickets breach at about 1.4 times the average rate.
4. **Review the Critical and High SLA targets.** A 98-99% breach rate means the targets are unrealistic or the process is failing. This data cannot say which, so it needs a closer look before any change.

The full write-up is in [`reports/IT_Incident_SLA_Findings_Report.pdf`](reports/IT_Incident_SLA_Findings_Report.pdf).

## Data

- Source: UCI Machine Learning Repository, [Incident Management Process Enriched Event Log](https://archive.ics.uci.edu/dataset/498/incident+management+process+enriched+event+log) (a ServiceNow incident log, Feb 2016 to Feb 2017).
- 141,712 rows, one per ticket update, covering 24,918 incidents.
- The raw CSV is not included here (about 44 MB). Download it from the link above and check the dataset page for its terms of use.

## Tools

SQL Server (SSMS) for cleaning and analysis, Power BI Desktop for the dashboard.

SQL techniques used: type conversion, `NULLIF` and `CASE` for cleaning, `GROUP BY` and `HAVING` aggregation, `JOIN` and subqueries, `DATEDIFF`, and the `LAG` window function with `PARTITION BY`.

## How the analysis works

1. **Load and check.** The CSV is loaded as text into `incident_raw`, then checked for row counts, the date format (day/month/year) and missing values (`?`).
2. **Clean.** Text dates become real dates, `?` becomes NULL, and columns get proper types in `incident_events_clean`.
3. **One row per incident.** The log has one row per update, so counting rows would overcount. The last update of each ticket (highest `sys_mod_count`) holds its final state and running totals, so that row is kept in `incident_final`. One duplicate was found and fixed.
4. **Analyse.** `incident_analysis` adds a breach flag, resolution hours and a reassignment bucket. Breach rates are broken down by priority, reassignment count, reopen, category and assignment group.
5. **Time in each state.** `LAG` brings each update's previous state and time onto the same row, so the time spent in each state can be added up (`state_changes`, then `state_time`).
6. **Dashboard.** Power BI loads `incident_analysis` and `state_time`, linked on the incident number.

## Repository structure

| Path | Contents |
|---|---|
| `sql/01_Data_Checks.sql` | Row counts, date format check, missing values |
| `sql/02_Clean_Data.sql` | Clean table, one row per incident, duplicate fix |
| `sql/03_Analysis.sql` | Analysis table, breach analysis, time in state |
| `sql/04_State_Time.sql` | Table of hours per state for Power BI |
| `sql/05_Fill_Missing_Group.sql` | Labels missing groups as "No group assigned" (run last) |
| `dashboard/incident_sla_dashboard.pbix` | Power BI dashboard (data is imported, so it opens without SQL Server) |
| `reports/IT_Incident_SLA_Findings_Report.pdf` | One-page findings report |
| `images/dashboard_overview.jpg` | Dashboard screenshot |

## How to reproduce

1. Download the CSV from the UCI link above.
2. In SQL Server Management Studio, import it with **Tasks, Import Flat File**, naming the table `incident_raw` and keeping every column as `nvarchar`.
3. Run the files in `sql/` in numbered order.
4. Open the `.pbix` file in Power BI Desktop.

## Limitations

- Times are clock hours, not working hours.
- The results show association, not cause. Long tickets also collect more reassignments, so part of the reassignment link may come from ticket duration.
- The assignment group is the last team that held the ticket, not necessarily the cause of the delay.
- SLA targets are not in the data, so the reason for the very high Critical and High breach rate cannot be determined.
- Five rows with out-of-order timestamps were excluded from time calculations, and one state value (`-100`, two incidents) was treated as a data error.

## Author

Akshaya K V, data analyst (career switcher from database administration).
[LinkedIn](https://linkedin.com/in/akshaya-k-vishnudas)
