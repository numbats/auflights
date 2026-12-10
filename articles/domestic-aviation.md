# Exploring Australian domestic aviation

This vignette explores monthly traffic, flight frequency, seat capacity
and route distance in `au_dom_routes` from **auflights**, covering
January 2016 to September 2025.

## Data and preparation

Each row describes a reported domestic airport pair in a month, with
traffic in both directions combined.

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
    theme(aspect.ratio = 1,
          panel.grid.minor = element_blank(),
          legend.position = "bottom",
          plot.title.position = "plot")
)
blue <- "#287A9B"
```

Show R code

``` r

dom <- au_dom_routes |>
  mutate(
    date = make_date(year, month),
    route = paste(origin_airport, dest_airport, sep = "–"),
    cairns = origin_airport == "CNS" | dest_airport == "CNS",
    period = case_when(
      year < 2020 ~ "Pre-COVID",
      year < 2023 ~ "COVID and transition",
      TRUE ~ "Recovery"
    ),
    period = factor(period, levels = c("Pre-COVID", "COVID and transition", "Recovery")),
    load_factor = n_passengers / na_if(n_seats, 0)
  )
```

Show R code

``` r

annual <- dom |>
  summarise(
    months = n_distinct(month[!is.na(n_passengers)]),
    passengers = sum(n_passengers, na.rm = TRUE),
    flights = sum(n_flights),
    seats = sum(n_seats),
    distance_km = mean(distance_km, na.rm = TRUE),
    .by = c(year, route, cairns)
  ) |>
  filter(months == 12) |>
  mutate(rank = min_rank(desc(passengers)), .by = year)

top_routes <- annual |>
  filter(year == 2024) |>
  slice_max(passengers, n = 10, with_ties = FALSE)
```

## Busiest domestic routes

The ten busiest domestic routes are ranked by total passenger movements
in 2024. Passenger and flight counts are displayed side by side to
compare travel demand and flight frequency. Melbourne–Sydney stands out
as the busiest route by both measures, followed by Brisbane–Sydney and
Brisbane–Melbourne.

Show R code

``` r

route_order <- top_routes |> arrange(passengers) |> pull(route)

top_routes |>
  mutate(route = factor(route, levels = route_order)) |>
  select(route, passengers, flights) |>
  pivot_longer(-route, names_to = "measure", values_to = "count") |>
  mutate(measure = factor(measure, levels = c("passengers", "flights"),
                          labels = c("Passengers", "Flights"))) |>
  ggplot(aes(count, route)) +
  geom_col(fill = blue) +
  facet_wrap(~ measure, scales = "free_x") +
  scale_x_continuous(labels = label_number(scale_cut = cut_short_scale())) +
  labs(title = "Busiest domestic routes in 2024",
       x = NULL, y = NULL) 
```

![](domestic-aviation_files/figure-html/fig-top-routes-1.png)

Figure 1: Passenger traffic and number of flights on the ten busiest
reported domestic routes in 2024.

## Changing route rankings

Domestic route rankings remained relatively stable outside the pandemic.
While Melbourne–Sydney remained the busiest route throughout the period,
Brisbane–Cairns (highlighted in orange) rose from 11th place to 3rd
during the COVID-19 pandemic before returning to its pre-pandemic
ranking. These changes highlight shifts in relative travel demand during
and after the pandemic.

Show R code

``` r

rank_routes <- annual |>
  filter(rank <= 10, year <= 2024) |>
  distinct(route)

rank_data <- annual |>
  filter(year <= 2024) |>
  semi_join(rank_routes, by = "route") |>
  select(year, route, cairns, rank) |>
  complete(nesting(route, cairns), year = seq(min(annual$year), 2024))

rank_data |>
  ggplot(aes(year, rank, group = route, colour = cairns)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.8, na.rm = TRUE) +
  geom_text(data = filter(rank_data, year == 2024, !is.na(rank)),
            aes(label = route), hjust = 0, nudge_x = 0.12,
            size = 2.6, check_overlap = TRUE, show.legend = FALSE) +
  scale_colour_manual(values = c(`FALSE` = "grey65", `TRUE` = "#D55E00"),
                      labels = c(`FALSE` = "Other routes", `TRUE` = "Cairns routes")) +
  scale_y_reverse(breaks = breaks_pretty(n = 8)) +
  scale_x_continuous(breaks = seq(min(annual$year), 2024),
                     expand = expansion(mult = c(0.02, 0.18))) +
  labs(title = "Changing route rankings", x = NULL, y = "Passenger rank",
       colour = NULL)
```

![](domestic-aviation_files/figure-html/fig-rankings-1.png)

Figure 2: Annual passenger rankings, highlighting Cairns routes that
entered the top ten.

## Distance, demand and capacity

This scatterplot explores route distance, passenger traffic, flight
frequency and seat utilisation in 2024. The busiest routes are
concentrated below 1,500 km, while several longer routes maintain high
load factors despite carrying fewer passengers. Each point represents a
domestic route, with size indicating the number of flights and colour
representing the load factor.

``` math
\text{Load factor} = \frac{\text{Passengers}}{\text{Seats offered}}
```

Show R code

``` r

annual |>
  filter(year == 2024, !is.na(flights), distance_km > 0) |>
  mutate(load_factor = passengers / na_if(seats, 0)) |>
  ggplot(aes(distance_km, passengers, size = flights, colour = load_factor)) +
  geom_point(alpha = 0.65) +
  scale_size_area(max_size = 9, labels = label_comma()) +
  scale_colour_viridis_c(labels = label_percent(), na.value = "grey65") +
  scale_x_continuous(labels = label_comma()) +
  scale_y_continuous(labels = label_number(scale_cut = cut_short_scale())) +
  labs(title = "Distance and passenger traffic in 2024",
       x = "Route distance (km)", y = "Annual passengers",
       size = "Annual flights", colour = "Load factor")
```

![](domestic-aviation_files/figure-html/fig-distance-1.png)

Figure 3: Annual passenger traffic by route distance, flight frequency
and seat utilisation in 2024.

## Traffic over time

Monthly domestic passenger traffic remained relatively stable before
COVID-19, with recurring seasonal fluctuations. Passenger numbers
dropped sharply in 2020, followed by an uneven recovery throughout 2021
and 2022. Traffic has since stabilised but generally remains below
pre-pandemic levels across the reported routes.

The calendar heatmap highlights seasonal patterns in domestic passenger
traffic, with generally higher volumes in January, July and October. The
sharp decline from April 2020 and gradual recovery throughout 2022 are
clearly visible. Grey cells indicate months not covered by the dataset.

Show R code

``` r

monthly <- dom |>
  filter(!is.na(n_passengers)) |>
  group_by(date) |>
  summarise(passengers = sum(n_passengers), .groups = "drop") |>
  complete(date = seq.Date(min(dom$date), max(dom$date), by = "month"))
```

Show R code

``` r

monthly |>
  ggplot(aes(date, passengers)) +
  annotate("rect", xmin = as.Date("2020-03-01"), xmax = as.Date("2023-01-01"),
           ymin = -Inf, ymax = Inf, fill = "grey70", alpha = 0.25) +
  geom_line(colour = blue, linewidth = 0.8) +
  scale_y_continuous(labels = label_number(scale_cut = cut_short_scale())) +
  labs(title = "Domestic passenger traffic over time",
       subtitle = "Shading marks the broad pandemic and transition period",
       x = NULL, y = "Reported passengers")
```

![](domestic-aviation_files/figure-html/fig-time-series-1.png)

Figure 4: Monthly passenger totals across reported domestic routes.

Show R code

``` r

monthly |>
  mutate(year = year(date), month = month(date)) |>
  select(year, month, passengers) |>
  complete(year = seq(min(year), max(year)), month = 1:12) |>
  mutate(month = factor(month, levels = 1:12, labels = month.abb),
         year = factor(year)) |>
  ggplot(aes(month, year, fill = passengers)) +
  geom_tile(colour = "white", linewidth = 0.4) +
  scale_fill_viridis_c(option = "C", na.value = "grey85",
                       labels = label_number(scale_cut = cut_short_scale())) +
  labs(title = "Seasonality and disruption", x = NULL, y = NULL,
       fill = "Passengers")
```

![](domestic-aviation_files/figure-html/fig-calendar-1.png)

Figure 5: Calendar heatmap of reported monthly domestic passenger
traffic.

## Summary

This vignette provides a brief exploration of Australian domestic
aviation using `au_dom_routes`. The visualisations highlight differences
in route popularity, passenger demand, seat utilisation and changes in
travel patterns over time. The dataset also offers opportunities for
further exploration of seasonality, aviation networks, forecasting and
transport economics.

## Data source

The data are derived from Bureau of Infrastructure and Transport
Research Economics (BITRE) aviation statistics. See the [package
website](https://numbats.github.io/auflights/) and [NUMBATs data
dictionary](https://numbat.space/data/auflights.html) for source
information and definitions.
