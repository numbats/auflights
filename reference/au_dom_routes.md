# Monthly top domestic routes in Australia

Monthly traffic on the busiest domestic airline routes in Australia,
including passengers, flights, seats and route distances by
origin–destination pair. Data cover revenue (paying) passengers on
regular public transport (RPT) services from 2016 onward.

## Usage

``` r
au_dom_routes
```

## Format

Data frame with columns:

- year:

  Calendar year, e.g. 2016.

- month:

  Calendar month 1–12 (1 = January, 12 = December).

- origin_city:

  Name of the origin city (e.g. "Sydney").

- dest_city:

  Name of the destination city (e.g. "Melbourne").

- origin_airport:

  Three-letter IATA code of the origin airport (e.g. "SYD" for Sydney).

- dest_airport:

  Three-letter IATA code of the destination airport (e.g. "MEL" for
  Melbourne).

- n_passengers:

  Number of revenue (paying) passengers carried on the route in that
  month, both directions combined.

- n_flights:

  Number of aircraft trips (flights) operated on the route in that
  month, both directions combined.

- n_seats:

  Total number of seats offered on flights on the route in that month
  (capacity), both directions combined.

- distance_km:

  Great-circle distance between the two airports, measured in
  kilometres.

## Source

Bureau of Infrastructure and Transport Research Economics (BITRE),
*Domestic aviation statistics – Top routes*. Data downloaded from
<https://www.bitre.gov.au/publications/ongoing/domestic_airline_activity-time_series>.

## Examples

``` r
au_dom_routes
#> # A tibble: 8,595 × 10
#>     year month origin_city dest_city origin_airport dest_airport n_passengers
#>    <dbl> <dbl> <chr>       <chr>     <chr>          <chr>               <dbl>
#>  1  2016     1 Albury      Sydney    ABX            SYD                 16007
#>  2  2016     2 Albury      Sydney    ABX            SYD                 16461
#>  3  2016     3 Albury      Sydney    ABX            SYD                 19486
#>  4  2016     4 Albury      Sydney    ABX            SYD                 19155
#>  5  2016     5 Albury      Sydney    ABX            SYD                 19278
#>  6  2016     6 Albury      Sydney    ABX            SYD                 17766
#>  7  2016     7 Albury      Sydney    ABX            SYD                 19599
#>  8  2016     8 Albury      Sydney    ABX            SYD                 20126
#>  9  2016     9 Albury      Sydney    ABX            SYD                 20218
#> 10  2016    10 Albury      Sydney    ABX            SYD                 19717
#> # ℹ 8,585 more rows
#> # ℹ 3 more variables: n_flights <dbl>, n_seats <dbl>, distance_km <dbl>
```
