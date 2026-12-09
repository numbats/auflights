# Australian international route activity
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
path <- "data-raw/original/International_airline_activity_CityPairs_2009toCurrent_0825.xlsx"

au_int_routes <- read_excel(
  path,
  sheet = "Data"
) |>
  clean_names() |>
  rename(
    origin_city = australian_port,
    dest_city = foreign_port,
    dest_country = country,
    n_passengers_in = pax_in,
    n_passengers_out = pax_out,
    freight_in_tonnes = freight_in,
    freight_out_tonnes = freight_out,
    mail_in_tonnes = mail_in,
    mail_out_tonnes = mail_out
  ) |>

  # Retain relevant variables
  select(
    year, month,
    origin_city, dest_city, dest_country,
    n_passengers_in, n_passengers_out,
    freight_in_tonnes, freight_out_tonnes,
    mail_in_tonnes, mail_out_tonnes
  ) |>
  mutate(
    year = as.integer(year),
    month = month(month)
  ) |>

  # Retain observations from 2016 onwards
  filter(year >= 2016) |>

  # Convert traffic measures to numeric values
  # Unavailable observations ("..") are recorded as NA
  mutate(
    across(
      c(
        n_passengers_in, n_passengers_out,
        freight_in_tonnes, freight_out_tonnes,
        mail_in_tonnes, mail_out_tonnes
      ),
      ~ parse_double(
        as.character(.x),
        na = c("", "NA", "..")
      )
    )
  )

# Export the cleaned dataset as a CSV file
write_csv(
  au_int_routes,
  "data-raw/au_int_routes.csv"
)

usethis::use_data(
  au_int_routes,
  overwrite = TRUE,
  compress = "xz"
)
