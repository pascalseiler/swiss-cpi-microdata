# ------------------------------------------------------------------------------
# compute_price_changes.R
# ------------------------------------------------------------------------------
# Computes price changes, log changes, durations, and indicators.
# ------------------------------------------------------------------------------

message("Computing price mechanics")

# Indicate in which months prices are actually collected
cpi_microdata %>%
  mutate(
    # assume aperiodically collected items are collected every month
    periodicity_string = ifelse(periodicity_string == "------------", "XXXXXXXXXXXX", periodicity_string),
  ) %>%
  mutate(
    collection_indicator = substr(periodicity_string, start = month, stop = month),
    collection_indicator = ifelse(collection_indicator == "X", 1, 0),
    collection_indicator = ifelse(series_counter_indicator == T, NA, collection_indicator)
  ) -> cpi_microdata

cpi_microdata %>%
  arrange(EP, outlet, series_counter_number, date) %>%
  group_by(series_counter_number) %>%
  mutate(
    price_log = log(price),
    price_log_diff = price_log - dplyr::lag(price_log, n = 1), 
    price_log_diff = ifelse(price_log_diff == 0, NA, price_log_diff),
    price_change_indicator = ifelse(!is.na(price_log_diff), 1, 0),

    # price per unit
    price_pu = price/quantity,
    price_pu_log = log(price_pu),
    price_pu_log_diff = price_pu_log - dplyr::lag(price_pu_log, n = 1), 
    price_pu_log_diff = ifelse(price_pu_log_diff == 0, NA, price_pu_log_diff),
    price_pu_change_indicator = ifelse(!is.na(price_pu_log_diff), 1, 0)
  ) %>%
  # No price change when good was not scheduled for price collection
  mutate(
    price_log_diff = ifelse(collection_indicator == 0, NA, price_log_diff),
    price_change_indicator = ifelse(collection_indicator == 0, NA, price_change_indicator),
    price_pu_log_diff = ifelse(collection_indicator == 0, NA, price_pu_log_diff),
    price_pu_change_indicator = ifelse(collection_indicator == 0, NA, price_pu_change_indicator),
  ) -> cpi_microdata

cpi_microdata %>%
  ungroup() %>%
  relocate(
    # time
    date, year, month,
    # basket
    COICOP,
    sector_agg, sector, 
    GP, HG, WG, IP, EP, oid, description,
    # outlet
    region, outlet, 
    # price series
    series_counter_number, series_counter_indicator, price_series, 
    # prices
    price, price_pre,
    quantity, quantity_pre,
    price_log, price_log_diff, price_change_indicator,
    price_pu, price_pu_log, price_pu_log_diff, price_pu_change_indicator,
    # price information
    replacement_code, sales_indicator, index_indicator, service_indicator,
    scanner_indicator, admin_price_indicator,
    collection_indicator, periodicity_code, periodicity_string,
    # weights
    item_weight, region_weight
  ) -> cpi_microdata