# Australian international airline city pairs
#
# Source: Bureau of Infrastructure and Transport Research Economics (BITRE)
# https://www.bitre.gov.au/statistics/aviation
#
# Package coverage: January 2016 – August 2025

# Load packages
library(readxl)
library(janitor)
library(dplyr)
library(lubridate)
library(readr)

# Import original data
path <- "data-raw/original/International_airline_activity_OpFltsSeats_0825_Tables.xlsx"

au_int_citypairs <- read_excel(
  path,
  sheet = "Data",
  skip = 11
) |>
  clean_names() |>
  mutate(
    year = year(month),
    month = month(month)
  ) |>

  # Retain relevant variables
  select(3:13, in_out, year, month) |>

  # Retain observations from 2016 onwards
  filter(year >= 2016)

# Export the cleaned dataset as a CSV file
write_csv(
  au_int_citypairs,
  "data-raw/au_int_citypairs.csv"
)

usethis::use_data(
  au_int_citypairs,
  overwrite = TRUE,
  compress = "xz"
)
