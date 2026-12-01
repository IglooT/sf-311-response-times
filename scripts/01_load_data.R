# SF 311 response-time analysis
# Question: For the same type of request, do some SF neighborhoods
#           wait longer for the city to close the case?
# Data: DataSF "311 Cases" opened in 2025 (graffiti and encampment categories)

# ---- 1. Packages ----
library(tidyverse)
library(janitor)
library(lubridate)

# ---- 2. Load data ----
cases_raw <- read_csv("data/311_cases.csv")
cases <- cases_raw |> clean_names()

# ---- 3. Calculate response time (days from opened to closed) ----
cases <- cases |>
  mutate(
    opened_dt = parse_date_time(opened, orders = "mdY IMSp", tz = "America/Los_Angeles"),
    closed_dt = parse_date_time(closed, orders = "mdY IMSp", tz = "America/Los_Angeles"),
    response_days = as.numeric(difftime(closed_dt, opened_dt, units = "days"))
  )

# ---- 4. Clean ----
# Combine graffiti labels, flag open cases, drop negative times and missing neighborhoods
cases_clean <- cases |>
  mutate(
    issue = if_else(str_detect(category, "Graffiti"), "Graffiti", category),
    is_open = is.na(closed_dt)
  ) |>
  filter(is.na(response_days) | response_days >= 0) |>
  filter(!is.na(analysis_neighborhood))

# Rows removed by cleaning (report this in the write-up)
nrow(cases)
nrow(cases_clean)

# ---- 5. Median response time by neighborhood (closed cases only) ----
neigh_summary <- cases_clean |>
  filter(!is_open) |>
  group_by(issue, analysis_neighborhood) |>
  summarise(n = n(), median_days = median(response_days), .groups = "drop") |>
  filter(n >= 100)

graffiti_summary <- cases_clean |>
  filter(!is_open, str_detect(category, "Graffiti")) |>
  group_by(category, analysis_neighborhood) |>
  summarise(n = n(), median_days = median(response_days), .groups = "drop") |>
  filter(n >= 100)

# ---- 6. Chart: encampment cases ----
neigh_summary |>
  filter(issue == "Encampment") |>
  ggplot(aes(x = median_days, y = reorder(analysis_neighborhood, median_days))) +
  geom_col() +
  labs(
    title = "Median days to close encampment cases, by neighborhood",
    subtitle = "SF 311 cases opened in 2025; neighborhoods with 100+ closed cases",
    x = "Median days to close",
    y = NULL
  )
ggsave("figures/encampment_by_neighborhood.png", width = 8, height = 10)

# ---- 7. Chart: public graffiti cases ----
graffiti_summary |>
  filter(category == "Graffiti Public") |>
  ggplot(aes(x = median_days, y = reorder(analysis_neighborhood, median_days))) +
  geom_col() +
  labs(
    title = "Median days to close public graffiti cases, by neighborhood",
    subtitle = "SF 311 cases opened in 2025; neighborhoods with 100+ closed cases",
    x = "Median days to close",
    y = NULL
  )
ggsave("figures/graffiti_public_by_neighborhood.png", width = 8, height = 10)

# ---- 8. Which agency handles the case matters ----
cases_clean |>
  filter(category == "Graffiti Public", !is_open) |>
  group_by(responsible_agency) |>
  summarise(n = n(), median_days = median(response_days)) |>
  arrange(desc(n)) |>
  head(10)