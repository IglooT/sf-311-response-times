# SF 311 Response-Time Analysis

Do some San Francisco neighborhoods wait longer than others for the same type of city service? This project analyzes ~159K San Francisco 311 service requests opened in 2025 to compare how long it takes to close public graffiti and encampment cases across neighborhoods.

## Key Findings

- **Public graffiti response times vary widely by neighborhood.** Median time to close ranged from about 1 day (Tenderloin) to about 17 days (Lakeshore), a gap of roughly 16 days for the same type of request.
- **Encampment response times are fast and much more uniform.** Median time to close was under 2 days in every neighborhood, ranging from about 0.3 days (Excelsior) to about 2 days (Bayview Hunters Point).
- **Neighborhood rankings reverse across categories.** Excelsior and Pacific Heights are among the slowest for graffiti but among the fastest for encampments, while the Tenderloin is the fastest for graffiti and mid-range for encampments. No neighborhood is consistently slow or fast, which suggests the differences come from how each request type is routed and handled rather than from a neighborhood being systematically favored or neglected.
- **Which agency handles a case matters more than where it is.** Most public graffiti cases go to Public Works (median ~5 days), but cases routed to the US Postal Service, AT&T, or the MTA Paint Shop took a median of 30 to 36 days, while Community Benefit District crews in the Tenderloin and SoMa closed cases in under a day. This likely explains much of the neighborhood gap in graffiti response times.

### Median days to close: public graffiti

![Median days to close public graffiti cases by neighborhood](figures/graffiti_public_by_neighborhood.png)

### Median days to close: encampments

![Median days to close encampment cases by neighborhood](figures/encampment_by_neighborhood.png)

## Data

- **Source:** [DataSF: 311 Cases](https://data.sfgov.org/) (San Francisco open data)
- **Scope:** ~159K cases (159,362 rows, 25 columns) opened in 2025; analysis uses closed cases in the public graffiti and encampment categories
- **Key fields:** category, opened and closed timestamps, status, analysis neighborhood, responsible agency

## Methods

1. **Cleaning:** standardized column names with `janitor::clean_names()` and parsed timestamps with `lubridate`
2. **Response time:** calculated as days from opened to closed for each case
3. **Filtering:** kept closed cases only, and only neighborhoods with 100+ closed cases so medians are stable
4. **Analysis:** compared median response time across neighborhoods within each request category, and broke down graffiti cases by responsible agency
5. **Visualization:** horizontal bar charts built with `ggplot2`

Medians are used instead of means because response times are right-skewed: a few very long cases would otherwise distort the results.

## Limitations

- **Closure is not completion.** Closed date reflects when a case was marked closed, not necessarily when the work was done.
- **Reporting is uneven.** Neighborhoods differ in how often residents report issues, so case counts do not measure actual need.
- **Descriptive only.** This analysis compares medians and does not test whether differences are statistically significant or control for case type, severity, or staffing.
- **One year of data.** Results reflect 2025 and may not hold in other years.
- **Small encampment gaps.** Encampment differences are under 2 days, so they should be read as minor rather than meaningful.

## Takeaway

Where a neighborhood sits in the response-time ranking depends heavily on the request type, which points to differences in agency workflows as a more likely driver than geography alone. A natural next step is to model response time with request type, agency, and neighborhood together and test which factors explain the gaps.

## How to Reproduce

1. Download the 2025 311 cases from [DataSF](https://data.sfgov.org/) and save it as `data/311_cases.csv` (the data folder is not tracked in git because of file size)
2. Open `sf-311-response-times.Rproj` in RStudio
3. Install packages: `install.packages(c("tidyverse", "janitor", "lubridate"))`
4. Run `scripts/01_load_data.R`, then `scripts/01_analysis.R`
5. Charts are saved to `figures/`

## Tools

R 4.6, RStudio, tidyverse (dplyr, ggplot2), janitor, lubridate, Git/GitHub

## Author

Kensho Fukami | Statistics, Cal Poly SLO | ken.fukami1120@gmail.com