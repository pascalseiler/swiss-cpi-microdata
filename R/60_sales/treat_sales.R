# ------------------------------------------------------------------------------
# treat_sales.R
# ------------------------------------------------------------------------------
# Treatment of temporary sales; if excluded: replaced by last non-sales price
# ------------------------------------------------------------------------------

if (TREATMENT$sales){
  message("Sales treatment: retaining sale prices as observed")
}else{
  message("Sales treatment: replacing sale prices with last non-sale price")
  # Treatment: Carry forward
  # The current period price is replaced by the price of the previous period
  cpi_microdata %>%
    arrange(EP, outlet, series_counter_number, date) %>%
    group_by(series_counter_number) %>%
    mutate(
      price = ifelse(sales_indicator == 1, NA, price),
      price = na.locf0(price)
    ) -> cpi_microdata
}
