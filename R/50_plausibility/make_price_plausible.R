# ------------------------------------------------------------------------------
# make_price_plausible.R
# ------------------------------------------------------------------------------
# Deterministic corrections for clear misreports in price level.
# ------------------------------------------------------------------------------

message("Correcting prices")

cpi_microdata <- cpi_microdata %>%
  mutate(
    price = ifelse(price <= 0, NA, price)
  ) %>%
  group_by(series_counter_number) %>%
  arrange(date) %>%
  mutate(price = na.locf(price)) %>%
  ungroup()
