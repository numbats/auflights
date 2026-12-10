

# auflights <a href="https://numbats.github.io/auflights/"><img src="man/figures/logo.svg" align="right" height="139" alt="auflights website" /></a>

<!-- README.md is generated from README.Rmd. Please edit that file -->

**auflights** provides historical Australian domestic and international
aviation data for teaching, exploratory data analysis and visualisation.
The package contains four tidy datasets derived from the Bureau of
Infrastructure and Transport Research Economics (BITRE), covering
passenger traffic, flights, seat capacity and freight movements.

## Installation

Install the development version from GitHub:

``` r
# install.packages("remotes")
remotes::install_github("numbats/auflights")
```

``` r
library(auflights)
```

## Included datasets

| Dataset | Description | Rows × columns | Period |
|----|----|----|----|
| `au_dom_routes` | Monthly traffic on selected major domestic routes, both directions combined, including route distance | 8,595 × 10 | Jan 2016–Sep 2025 |
| `au_int_airlines` | Monthly inbound and outbound passenger, flight and seat counts by airline and country of service | 11,179 × 10 | Jan 2016–Aug 2025 |
| `au_int_citypairs` | International scheduled flights, seat capacity and stops by airline, route, city pair and direction | 56,278 × 14 | Jan 2016–Aug 2025 |
| `au_int_routes` | Monthly international city-pair passenger, freight and mail movements by direction | 18,850 × 11 | Jan 2016–Dec 2025 |

## Exploring the data

``` r
library(auflights)
library(dplyr)
library(ggplot2)

theme_set(theme_minimal(base_size = 12) +
  theme(aspect.ratio = 1,
        panel.grid.minor = element_blank(),
        plot.title.position = "plot"))
```

### Domestic aviation

Monthly passenger movements across reported domestic routes illustrate
seasonal variation, the disruption caused by COVID-19 and the subsequent
recovery.

``` r
au_dom_routes |>
  filter(!is.na(n_passengers)) |>
  summarise(passengers = sum(n_passengers), .by = c(year, month)) |>
  mutate(date = as.Date(sprintf("%04d-%02d-01", year, month))) |>
  ggplot(aes(date, passengers / 1e6)) +
  geom_line(colour = "#287A9B", linewidth = 0.8) +
  labs(title = "Domestic passenger traffic",
       x = NULL, y = "Monthly passengers (millions)")
```

<img src="man/figures/README-domestic-traffic-1.png"
style="width:100.0%" />

[Explore Australian domestic
aviation](https://numbats.github.io/auflights/articles/domestic-aviation.html)
for further analysis of route rankings, seat utilisation and
seasonality.

### International aviation

The international aviation datasets provide insights into passenger
movements, airline activity, flight frequency, seat capacity and freight
transportation. The following example uses `au_int_airlines` to identify
the ten leading countries of service by total inbound passenger
movements across the available period.

For further examples and visualisations, see the [International aviation
vignette](https://numbats.github.io/auflights/articles/international_aviation.html).

``` r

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

The ten busiest international airlines in 2024 are ranked by reported
inbound and outbound passenger movements combined.

``` r
au_int_airlines |>
  filter(year == 2024,
         !is.na(n_passengers_in) | !is.na(n_passengers_out)) |>
  summarise(passengers = sum(n_passengers_in, n_passengers_out,
                             na.rm = TRUE), .by = airline) |>
  slice_max(passengers, n = 10, with_ties = FALSE) |>
  ggplot(aes(passengers / 1e6, reorder(airline, passengers))) +
  geom_col(fill = "#287A9B") +
  labs(title = "Busiest international airlines in 2024",
       x = "Annual passengers (millions)", y = NULL)
```

<img src="man/figures/README-international-airlines-1.png"
style="width:100.0%" />

[Explore Australian international
aviation](https://numbats.github.io/auflights/articles/international_aviation.html)
for further analysis of regional connectivity, service patterns and
freight traffic.

## Data source and reproducibility

Data are sourced from the [Bureau of Infrastructure and Transport
Research Economics (BITRE)](https://www.bitre.gov.au/). Original
workbooks, cleaning scripts and cleaned CSV snapshots are available in
`data-raw/`, with bundled R datasets in `data/`.

## Contributions

Feedback, bug reports and contributions are welcome via [GitHub
issues](https://github.com/numbats/auflights/issues) and [pull
requests](https://github.com/numbats/auflights/pulls).
