# Exploring Australian international aviation

This vignette explores international aviation activity using three
datasets from **auflights**. We examine passenger traffic, airline
popularity, regional connectivity and freight movements. Cross-sectional
comparisons focus on 2024, a complete calendar year shared by all three
datasets.

## Data and preparation

The three datasets offer different perspectives on international
aviation:

| Dataset | Information |
|----|----|
| `au_int_airlines` | Monthly passenger, flight and seat counts by airline and country. |
| `au_int_citypairs` | Monthly flights, maximum seats and intermediate stops by city pair, airline and direction. |
| `au_int_routes` | Monthly passenger, freight and mail movements between Australian and international cities. |

All three datasets begin in 2016. Their reporting coverage in 2025
differs, so annual comparisons use 2024.

Show R code

``` r

library(auflights)
library(dplyr)
library(tidyr)
library(ggplot2)
library(lubridate)
library(forcats)
library(scales)

theme_set(
  theme_minimal(base_size = 12) +
    theme(
      aspect.ratio = 1,
      panel.grid.minor = element_blank(),
      legend.position = "bottom",
      plot.title.position = "plot"
    )
)

blue <- "#287A9B"
```

## International passenger traffic over time

Monthly inbound and outbound passenger traffic exhibit similar trends
and recurring seasonal fluctuations. International travel fell
dramatically in 2020, remained near zero for much of 2021 and recovered
steadily from 2022 onwards, reaching pre-pandemic levels during peak
travel months by 2024–2025.

Show R code

``` r

au_int_airlines |>
  mutate(date = make_date(year, month)) |>
  pivot_longer(
    cols = c(n_passengers_in, n_passengers_out),
    names_to = "direction",
    values_to = "passengers"
  ) |>
  filter(!is.na(passengers)) |>
  summarise(passengers = sum(passengers), .by = c(date, direction)) |>
  mutate(direction = recode(direction,
    n_passengers_in = "Inbound",
    n_passengers_out = "Outbound"
  )) |>
  complete(date = seq.Date(min(date), max(date), by = "month"), direction) |>
  ggplot(aes(date, passengers, colour = direction)) +
  geom_line(linewidth = 0.8) +
  scale_colour_manual(values = c("Inbound" = blue, "Outbound" = "#D97732")) +
  scale_y_continuous(labels = label_number(scale_cut = cut_short_scale())) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y") +
  labs(title = "International passenger traffic",
       x = NULL, y = "Monthly passengers", colour = NULL) 
```

![](international_aviation_files/figure-html/fig-monthly-passengers-1.png)

Figure 1: Monthly reported international passenger movements by
direction.

## Busiest international airlines

Qantas Airways was the busiest international airline serving Australia
in 2024, with approximately 7.5 million passenger movements, followed by
Jetstar and Singapore Airlines.

Show R code

``` r

au_int_airlines |>
  filter(year == 2024) |>
  filter(!is.na(n_passengers_in) | !is.na(n_passengers_out)) |>
  summarise(
    passengers = sum(n_passengers_in, n_passengers_out, na.rm = TRUE),
    .by = airline
  ) |>
  slice_max(passengers, n = 10, with_ties = FALSE) |>
  ggplot(aes(passengers, fct_reorder(airline, passengers))) +
  geom_col(fill = blue) +
  scale_x_continuous(labels = label_number(scale_cut = cut_short_scale())) +
  labs(title = "Busiest international airlines in 2024",
       x = "Annual passengers", y = NULL)
```

![](international_aviation_files/figure-html/fig-airlines-1.png)

Figure 2: Ten airlines with the highest reported international passenger
volumes in 2024.

## International flights by region

Southeast Asia was Australia’s busiest international aviation region in
2024, with approximately 77,000 reported flights, followed by New
Zealand and Northeast Asia. The chart highlights the concentration of
international flight activity in nearby regions. Regions are classified
according to the international airport location (`port_region`).

Show R code

``` r

au_int_citypairs |>
  filter(year == 2024) |>
  summarise(flights = sum(all_flights, na.rm = TRUE), .by = port_region) |>
  ggplot(aes(flights, fct_reorder(port_region, flights))) +
  geom_col(fill = blue) +
  scale_x_continuous(labels = label_number(scale_cut = cut_short_scale())) +
  labs(title = "International flights by region in 2024",
       x = "Annual flights", y = NULL)
```

![](international_aviation_files/figure-html/fig-regions-1.png)

Figure 3: Reported inbound and outbound flights by international port
region in 2024.

## Non-stop and stopping services

Non-stop services dominated outbound international flights from
Australia’s eight busiest international cities in 2024. Adelaide had the
highest proportion of services with intermediate stops (approximately
19%), while Cairns, Gold Coast and Darwin recorded exclusively non-stop
services.

Show R code

``` r

outbound <- au_int_citypairs |>
  filter(year == 2024, in_out == "O")

top_cities <- outbound |>
  summarise(flights = sum(all_flights), .by = australian) |>
  slice_max(flights, n = 8, with_ties = FALSE) |>
  arrange(flights)

outbound |>
  filter(australian %in% top_cities$australian) |>
  mutate(service = if_else(stops == 0, "Non-stop", "With stops"),
         australian = factor(australian, levels = top_cities$australian)) |>
  summarise(flights = sum(all_flights), .by = c(australian, service)) |>
  ggplot(aes(flights, australian, fill = service)) +
  geom_col(position = "fill") +
  scale_fill_manual(values = c("Non-stop" = blue, "With stops" = "#D97732")) +
  scale_x_continuous(labels = label_percent()) +
  labs(title = "Non-stop and stopping services in 2024",
       x = "Proportion of outbound flights", y = NULL, fill = NULL)
```

![](international_aviation_files/figure-html/fig-stops-1.png)

Figure 4: Share of outbound flights by number of intermediate stops for
the eight busiest Australian cities.

## Busiest international cities

Singapore was Australia’s busiest international city connection in 2024,
with approximately six million passenger movements, followed by Auckland
and Denpasar. The rankings highlight the importance of Asia-Pacific
cities and major international aviation hubs such as Dubai and Doha.
Passenger totals combine inbound and outbound movements across all
reported Australian cities.

Show R code

``` r

cities <- au_int_routes |>
  filter(year == 2024) |>
  summarise(
    passengers = sum(n_passengers_in, n_passengers_out, na.rm = TRUE),
    freight = sum(freight_in_tonnes, freight_out_tonnes, na.rm = TRUE),
    passenger_reported = any(!is.na(n_passengers_in) | !is.na(n_passengers_out)),
    freight_reported = any(!is.na(freight_in_tonnes) | !is.na(freight_out_tonnes)),
    .by = c(dest_city, dest_country)
  ) |>
  mutate(
    passengers = if_else(passenger_reported, passengers, NA_real_),
    freight = if_else(freight_reported, freight, NA_real_)
  )
```

Show R code

``` r

cities |>
  filter(!is.na(passengers)) |>
  slice_max(passengers, n = 10, with_ties = FALSE) |>
  ggplot(aes(passengers, fct_reorder(dest_city, passengers))) +
  geom_col(fill = blue) +
  scale_x_continuous(labels = label_number(scale_cut = cut_short_scale())) +
  labs(title = "Busiest international cities in 2024",
       x = "Annual passengers", y = NULL)
```

![](international_aviation_files/figure-html/fig-cities-1.png)

Figure 5: Ten international cities with the highest reported passenger
traffic to and from Australia in 2024.

## Passenger and freight movements

Passenger and freight volumes generally exhibit a positive relationship,
although several cities display distinct patterns. Singapore leads both
measures, while Hong Kong handles relatively high freight volumes
compared with its passenger traffic. In contrast, Denpasar records high
passenger volumes but comparatively little freight, highlighting
differences in the roles of international aviation destinations.

Show R code

``` r

freight_cities <- cities |>
  filter(!is.na(passengers), !is.na(freight))

freight_cities |>
  ggplot(aes(passengers, freight)) +
  geom_point(colour = blue, alpha = 0.7, size = 2.5) +
  geom_text(
    data = freight_cities |>
      filter(dest_city %in% c("Singapore", "Hong Kong", "Denpasar", "Auckland")),
    aes(label = dest_city),
    vjust = -0.8, size = 3.2, check_overlap = TRUE
  ) +
  scale_x_continuous(labels = label_number(scale_cut = cut_short_scale()),
                     expand = expansion(mult = c(0.03, 0.16))) +
  scale_y_continuous(labels = label_number(scale_cut = cut_short_scale()),
                     expand = expansion(mult = c(0.03, 0.12))) +
  labs(title = "Passenger and freight movements in 2024",
       x = "Annual passengers", y = "Annual freight (tonnes)")
```

![](international_aviation_files/figure-html/fig-freight-1.png)

Figure 6: Reported annual passenger and freight movements by
international city in 2024.

## Summary

This vignette provides a brief exploration of Australian international
aviation using the three international datasets in **auflights**. The
visualisations highlight changes in passenger traffic, airline activity,
and freight movements. These datasets also offer opportunities for
further exploration of airline competition, aviation networks,
seasonality and transport economics.

## Data source

The data are derived from Bureau of Infrastructure and Transport
Research Economics (BITRE) aviation statistics. See the [package
website](https://numbats.github.io/auflights/) and [NUMBATs data
dictionary](https://numbat.space/data/auflights.html) for source
information and definitions.
