# ------------------------------------------------------------------------------
# make_quantity_plausible.R
# ------------------------------------------------------------------------------
# Deterministic corrections for known unit changes and reporting errors.
# ------------------------------------------------------------------------------

message("Correcting quantities")

cpi_microdata <- cpi_microdata %>%
  mutate(
    quantity = ifelse(quantity <= 0, 1, quantity)
  )

# treat quantity jumps 
if (TREATMENT$outlier_quantity > 0){
  cpi_microdata %>%
    group_by(series_counter_number) %>%
    mutate(
      quantity_factor = log(quantity)/dplyr::lag(log(quantity), n = 1),
    ) %>%
    mutate(
      quantity_factor = ifelse(series_counter_indicator == TRUE, 1, quantity_factor)
    ) %>%
    mutate(
      quantity = ifelse(quantity_factor > TREATMENT$outlier_quantity | quantity_factor < 1/TREATMENT$outlier_quantity, NA, quantity)
    ) %>%
    group_by(series_counter_number) %>%
    mutate(
      quantity = na.locf0(quantity)
    ) %>%
    ungroup() %>%
    select(-quantity_factor) -> cpi_microdata
}