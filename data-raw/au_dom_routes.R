# Australian domestic aviation routes
#
# Source: Bureau of Infrastructure and Transport Research Economics (BITRE)
# https://www.bitre.gov.au/statistics/aviation
#
# Original coverage: July 2014 – September 2025
# Package coverage: January 2016 – September 2025

# Load packages
library(readxl)
library(janitor)
library(dplyr)
library(tidyr)
library(stringr)
library(readr)

# Import original data
path <- "data-raw/original/TopRoutesJuly2014September2025.xlsx"

au_dom_routes <- read_excel(
  path,
  sheet = "Top Routes",
  skip = 13
) |>
  clean_names() |>

  # Separate city pairs and rename variables
  separate(
    col = city_pair_route_21,
    into = c("origin_city", "dest_city")
  ) |>
  rename(
    origin_airport = city_pair_route_1,
    dest_airport = x2,
    n_passengers = revenue_5,
    n_flights = aircraft_6,
    n_seats = seats_11,
    distance_km = distance
  ) |>

  # Remove additional header rows and retain relevant variables
  slice(-1, -2) |>
  select(
    year, month,
    origin_city, dest_city,
    origin_airport, dest_airport,
    n_passengers, n_flights, n_seats,
    distance_km
  ) |>

  # Convert distance to numeric
  mutate(
    distance_km = as.numeric(distance_km)
  ) |>

  # Retain observations from 2016 onwards
  filter(year >= 2016) |>

  # Convert traffic measures to numeric values
  # No flights are recorded as zero.
  # Unavailable or withheld observations are recorded as NA.
  mutate(
    across(
      c(n_passengers, n_flights, n_seats),
      ~ case_when(
        str_detect(
          as.character(.x),
          regex("no flights|covid", ignore_case = TRUE)
        ) ~ 0,

        str_detect(
          as.character(.x),
          regex(
            "data not available|not available for release|data not released",
            ignore_case = TRUE
          )
        ) ~ NA_real_,

        TRUE ~ parse_number(as.character(.x))
      )
    )
  ) |>

  mutate(
    n_flights = if_else(n_passengers == 0, 0, n_flights),
    n_seats = if_else(n_passengers == 0, 0, n_seats)
  )


write_csv(
  au_dom_routes,
  "data-raw/au_dom_routes.csv"
)

usethis::use_data(
  au_dom_routes,
  overwrite = TRUE,
  compress = "xz"
)
