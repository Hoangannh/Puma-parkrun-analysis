# Data dictionary: `data/clean/clean-data.csv.gz`

One row per finish: **15,721 rows**, **4,575 identified runners**, 7 parkruns × 11 weeks.

| Column | Type | Description | Example |
|---|---|---|---|
| `name_id` | string | Random runner ID. `UNK` = finisher without a parkrun barcode (unidentified) | `R02867` |
| `Position` | integer | Overall finishing position in that event | `1` |
| `Gender` | char | `M` / `F` | `F` |
| `Age Group` | string | parkrun age category (S = senior, V = veteran, J = junior; M/W; age band) | `SW20-24` |
| `Club` | string | Running club, if the runner has one | `NA` |
| `parkrun` | string | Location, taken from the source file name | `broadpark` |
| `week` | integer | Event order within the location, 1 to 11 | `1` |
| `grade` | numeric | Age grade %: finish time compared with the world-standard time for the runner's age and gender | `74` |
| `position_by_gender` | integer | Finishing position among runners of the same gender | `1` |
| `Time_seconds` | integer | Finish time in seconds | `1200` |
| `Time_hms` | string | Finish time as H:MM:SS | `0:20:00` |
| `Pb_time` | string | Personal best at that location (explicit `PB` text, else this run if `New PB!`, else fastest observed) | `0:19:20` |
| `First_timer` | logical | `TRUE` if this was the runner's first run at that location | `FALSE` |

**Analysis definitions used in the reports**
- *Elite runner*: age grade ≥ 70% (≥ 80% = world-class)
- *Highly consistent*: attended 5+ of the 11 weeks at a location; *moderately consistent*: 3 to 4 weeks; *occasional*: 1 to 2 weeks
- *Unique runners*: distinct `name_id` excluding `UNK`
