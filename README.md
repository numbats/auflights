
# auflights <a href="https://numbats.github.io/auflights/"><img src="man/figures/logo.svg" align="right" height="139" alt="auflights website" /></a>

<!-- README.md is generated from README.Rmd. Please edit that file -->

## auflights

Australian aviation data for teaching, exploratory analysis and
visualisation. The package contains four historical datasets derived
from BITRE workbooks.

## Installation

``` r
remotes::install_github("numbats/auflights")
library(auflights)
```

## Included datasets

| Dataset | Description | Rows × columns (cleaned CSV) | Period |
|----|----|----|----|
| `au_dom_routes` | Monthly top domestic city-pair traffic, both directions combined | 8,595 × 9 | Jan 2016–Sep 2025 |
| `au_int_airlines` | Monthly international traffic by airline and country of service | 11,179 × 9 | Jan 2016–Aug 2025 |
| `au_int_citypairs` | International scheduled flights and seat capacity by airline, route and city pair | 56,278 × 14 | Jan 2016–Aug 2025 |
| `au_int_routes` | International city-pair passenger movements | 18,850 × 7 | Jan 2016–Aug 2025 |

## Example

``` r
library(auflights)
library(dplyr)
library(ggplot2)

au_dom_routes |>
  filter(origin_city == "Sydney" | dest_city == "Sydney", year >= 2019) |>
  group_by(year, month) |>
  summarise(passengers = sum(n_passengers, na.rm = TRUE), .groups = "drop") |>
  mutate(date = as.Date(sprintf("%04d-%02d-01", year, month))) |>
  ggplot(aes(date, passengers)) +
  geom_line() +
  labs(title = "Reported passenger movements on top Sydney routes",
       x = NULL, y = "Passengers")
```

## Example: international inbound passengers by country

``` r
library(auflights)
library(dplyr)
library(ggplot2)

in_passengers <- au_int_airlines |>
  group_by(country) |>
  summarise(inbound = sum(n_passengers_in, na.rm = TRUE)) |>
  arrange(desc(inbound)) |> 
  slice_head(n = 10)
kableExtra::kable(in_passengers)
```

| country              |  inbound |
|:---------------------|---------:|
| New Zealand          | 27249699 |
| Singapore            | 21602843 |
| United Arab Emirates | 13327142 |
| Indonesia            | 12132675 |
| USA                  | 10773639 |
| China                | 10316992 |
| Malaysia             |  9100647 |
| Hong Kong (SAR)      |  8304588 |
| Japan                |  5528996 |
| Thailand             |  5424765 |

## Reproducibility and updates

Original workbooks are in `data-raw/original/`, cleaning scripts and CSV
snapshots in `data-raw/`, and bundled R data in `data/`. The package is
a fixed teaching snapshot, not a live API. New releases can be obtained
from [BITRE](https://www.bitre.gov.au/).

## Contributions

Feel free to open issues or pull requests. Feedback and extensions are
always welcome!
