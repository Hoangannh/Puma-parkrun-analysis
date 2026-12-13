# 🏃 Puma × parkrun: Data-Driven Marketing Strategy for Ōtautahi Christchurch

![R](https://img.shields.io/badge/R-4.4-276DC3?logo=r&logoColor=white)
![tidyverse](https://img.shields.io/badge/tidyverse-data%20wrangling-1A162D)
![ggplot2](https://img.shields.io/badge/ggplot2-visualisation-E46B4A)
![R Markdown](https://img.shields.io/badge/R%20Markdown-reports-75AADB?logo=rstudio&logoColor=white)
![sf](https://img.shields.io/badge/sf-geospatial-4C9F70)
![Trello](https://img.shields.io/badge/Trello-project%20management-0052CC?logo=trello&logoColor=white)

> **Messy web data → a clean, anonymised dataset → clear marketing recommendations.**
> A 3-person data consulting project I **led** for the *Data Wrangling* course (DATA422) in the
> Master of Applied Data Science, University of Canterbury (2025).

---

## 📌 At a glance

| | |
|---|---|
| **Client brief** | Puma wants to market to runners at the 7 parkrun events in Ōtautahi Christchurch: *where, and to whom?* |
| **Raw data** | 74 messy files scraped from the parkrun website: 11 weeks × 7 locations, with several variables jammed into single text cells |
| **Output** | One tidy, anonymised dataset (**15,721 finishes, 4,575 runners**), a reproducible R pipeline, and two reports for two audiences |
| **My role** | **Team lead:** planned the work, ran weekly meetings on Trello, built the anonymisation step, wrote the elite and consistent runner analysis, and owned the final stakeholder report |
| **Tools** | R (tidyverse, stringr, ggplot2, sf, leaflet, kableExtra), R Markdown, Git/GitHub, Trello |

## 💡 Key findings

| # | Business question | Answer |
|---|---|---|
| 1 | Which parkrun reaches the most people? | **Hagley**: 2,306 unique runners, twice the next location (Riverlution, 1,132) |
| 2 | Do new people come each week? | **Yes:** about **1 in 5** runners each week is a first timer at that location, so there is a steady flow of new audience |
| 3 | Do runners move between parkruns? | **26.6%** of runners attended more than one location, so advertising everywhere buys a lot of the same eyes twice |
| 4 | Where are the elite runners (age grade ≥ 70%)? | **Hagley** (487), then Scarborough, which has the **highest elite share (9.4%)**, then Pegasus |
| 5 | Where are the most consistent runners? | Hagley has the most in absolute terms; **Pegasus (21.5%)** and **Foster (18.5%)** have the most loyal runner base |
| 6 | Does distance predict mixing? | **Yes:** nearby pairs mix far more (Hagley and Riverlution are 3 km apart and share the most runners) |

**Recommendation:** Make **Hagley** the anchor location. Add **distant** locations such as **Pegasus or Foster**,
not neighbours like Riverlution, to reach new people instead of the same audience twice.

<p align="center">
  <img src="images/q1_unique_runners.png" width="49%" alt="Unique runners by parkrun">
  <img src="images/q2_first_timers.png" width="49%" alt="Share of first timers per week">
</p>
<p align="center">
  <img src="images/q4_elite_runners.png" width="49%" alt="Elite runners by location and gender">
  <img src="images/q5_consistent_runners.png" width="49%" alt="Share of highly consistent runners by location">
</p>

## 📄 Deliverables

| Report | Audience | |
|---|---|---|
| **Stakeholder report** | Puma executive team (non-technical): answers, charts, recommendations | [PDF](reports/final_stakeholder_report.pdf) · [Rmd](reports/final_stakeholder_report.Rmd) |
| **Technical report** | Puma data scientists: data dictionary, pipeline, assumptions, limitations, future work | [PDF](reports/final_technical_report.pdf) · [Rmd](reports/final_technical_report.Rmd) |
| **Clean dataset** | Anyone continuing the analysis | [`data/clean/clean-data.csv.gz`](data/clean/clean-data.csv.gz) · [data dictionary](docs/DATA_DICTIONARY.md) |

## 🔧 The data wrangling challenge

Each raw row came in like this, with name, run count, gender, position, club milestones, age group and age grade all in **one cell**:

```text
"Jane DOE51 parkruns | Female 1 | Member of the 50 Club SW20-24 | 74.00%", ..., "20:00PB 19:20"
```

…and the pipeline turns it into a tidy, anonymised row:

| name_id | parkrun | week | Gender | Age Group | grade | Time_hms | Pb_time | First_timer |
|---|---|---|---|---|---|---|---|---|
| R02867 | broadpark | 1 | F | SW20-24 | 74.00 | 0:20:00 | 0:19:20 | FALSE |

### Pipeline

```mermaid
flowchart LR
    A[74 raw files<br/>11 weeks × 7 parkruns] --> B[00_clean.R<br/>combine files,<br/>split age group / grade,<br/>gender position]
    B --> C[01_clean_time_pb_first.R<br/>times → seconds & H:M:S,<br/>PB logic, First-timer flag]
    C --> D[02_anonymise.R<br/>parse runner cell,<br/>names → random IDs]
    D --> E[(clean-data.csv.gz<br/>15,721 rows)]
    E --> F[04 · participation &<br/>new runners]
    E --> G[05 · elite &<br/>consistent runners]
    E --> H[R Markdown reports<br/>incl. sf distance analysis]
    E --> I[06 · README figures]
```

Techniques used:
- **Regex parsing** (`stringr`) to pull 6+ variables out of free-text cells, such as names, run counts, club milestones, age groups and age grades
- **Rule-based PB logic**: take the explicit `PB mm:ss` text if present, else `New PB!` means this run is the PB, else the fastest observed time
- **Privacy by design**: names are dropped and every runner gets an opaque random ID (see [Privacy](#-privacy--ethics))
- **Geospatial analysis** (`sf`): pairwise distances between parkruns compared with a runner "mixing score"
- **Reproducibility**: one `source()` chain from raw files to the final gzipped CSV; the reports knit straight from the clean data

## 👥 Leadership & project management

I led a team of three (Hoang Anh Nguyen as lead, with Daniel Lloyd and Guo Tang). We ran the project like a small consultancy:

- Broke the client's six questions into **Trello cards**, each with an owner, a label (Cleaning / Analysis / Visualisation / Reporting / Documentation) and a due date
- Ran **weekly meetings** and posted a board snapshot every week so blockers came up early
- Used a **branching workflow** on GitHub (`main` plus a `Reporting` branch) so parallel work did not overwrite itself
- Took ownership of the final integration and the stakeholder report

<details>
<summary><b>📋 Weekly Trello board snapshots (click to expand)</b></summary>

| Week | Board |
|---|---|
| Week 7: project setup | ![Week 7](project-management/trello/week-07.png) |
| Week 8 | ![Week 8](project-management/trello/week-08.png) |
| Week 9 | ![Week 9](project-management/trello/week-09.png) |
| Week 10 | ![Week 10](project-management/trello/week-10.png) |
| Week 11: final week | ![Week 11](project-management/trello/week-11a.png) ![Week 11](project-management/trello/week-11b.png) ![Week 11](project-management/trello/week-11c.png) |

</details>

**Who did what**

| Member | Main contributions |
|---|---|
| **Hoang Anh Nguyen** (lead) | Project setup, Trello board and timeline, raw file conversion script, cleaning and anonymising the `parkrunner` column, Q4 and Q5 (elite and consistent runners), final stakeholder report, README, GitHub setup |
| Daniel Lloyd | Combining raw files (`00_clean.R`), Q3 and Q6 (runner mixing and distance analysis), report template, consolidating both reports |
| Guo Tang | Time, PB and first-timer cleaning (`01_clean_time_pb_first.R`), Q1 and Q2 (audience size and new runners) |

## 🗂️ Repository structure

```text
puma-parkrun-analysis/
├── src/
│   ├── change_to_csv_file.py                 # adds .csv extensions to the raw scraped files
│   ├── 00_clean.R                            # combine 74 files, first-pass cleaning
│   ├── 01_clean_time_pb_first.R              # time, PB and first-timer features
│   ├── 02_anonymise.R                        # parse runner cell, anonymise, write clean CSV
│   ├── 04_participation_new_runner_analysis.R   # Q1 & Q2
│   ├── 05_elite_consistent_runner_analysis.R    # Q4 & Q5
│   └── 06_make_readme_figures.R              # charts used in this README
├── data/
│   ├── raw/          # not published (contains real names), see data/raw/README.md
│   └── clean/clean-data.csv.gz
├── reports/          # stakeholder and technical reports (Rmd + PDF)
├── images/           # README figures
├── project-management/trello/   # weekly board snapshots
└── docs/DATA_DICTIONARY.md
```

## ▶️ Reproduce

```r
# from the repository root, in R (4.4+)
install.packages(c("tidyverse", "R.utils", "kableExtra", "patchwork", "sf",
                   "leaflet", "leaflet.extras", "crunch", "rmarkdown"))

source("src/04_participation_new_runner_analysis.R")   # Q1 & Q2
source("src/05_elite_consistent_runner_analysis.R")    # Q4 & Q5
source("src/06_make_readme_figures.R")                 # README charts
rmarkdown::render("reports/final_stakeholder_report.Rmd")
rmarkdown::render("reports/final_technical_report.Rmd")

# Rebuilding the clean dataset needs the raw files in data/raw/ (not published):
source("src/02_anonymise.R")   # runs 00 → 01 → 02 and writes data/clean/clean-data.csv.gz
```

## 🔒 Privacy & ethics

The raw parkrun results contain runners' **full names**, so they are **not published** here.
The coursework version used a Caesar cipher to hide names. Because a cipher can be reversed, I replaced it
with **opaque random IDs** (`R00001`…) before making this repository public. Runners are grouped exactly as
before, so every figure and result is unchanged. Rebuilding from the raw files reproduces the published
dataset byte for byte.

## 🚀 What I'd do next

- Pull results straight from the parkrun website instead of using saved files, so the dataset refreshes every week
- Track runners across more weeks to measure retention, not just attendance
- Turn the "mixing vs distance" relationship into a model to choose the best *set* of advertising locations

---

<sub>Academic project for DATA422 Data Wrangling, University of Canterbury, 2025. "Puma" is the client in the course's scenario brief; this work is not affiliated with or endorsed by Puma or parkrun.</sub>
