# Raw data (not published)

The pipeline expects the **74 raw parkrun result files** here (`<parkrun>_results_<event>`, e.g. `hagley_results_518`):
11 consecutive weeks for each of the 7 parkrun locations in Ōtautahi Christchurch
(Broadpark, Foster, Hagley, Halswell Quarry, Pegasus, Riverlution, Scarborough).

They are **not included in this repository** because they contain runners' full names.
The published, anonymised output of the pipeline is [`../clean/clean-data.csv.gz`](../clean/clean-data.csv.gz).

Each file has the columns `Position, parkrunner, Gender, Age Group, Club, Time`. Several variables are packed
into single text cells. For example, `parkrunner` holds the name, number of parkruns, gender, gender position, club
milestones, age group and age grade together.
