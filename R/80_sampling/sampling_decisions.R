# ------------------------------------------------------------------------------
# sampling_decisions.R
# ------------------------------------------------------------------------------
# This script applies economically motivated sampling decisions:
#   - exclusion of scanner data
#   - exclusion of index-based items
#   - exclusion of administered prices
#   - treatment of outliers in price changes
# ------------------------------------------------------------------------------

message("Applying sampling decisions")

# Scanner data treatment: remove scanner data
if (!TREATMENT$scanner){
  cpi_microdata %>% filter(scanner_indicator != 1) -> cpi_microdata
} 

# Index indicator treatment
# Identification via FSO indicator
if (!TREATMENT$index){
  cpi_microdata %>%
    filter(index_indicator != 1) %>%
    filter(!(IP %in% c(4008, 4004, 7035, 7138, 9091, 9151, 9480, 9514, 9517,
                       9520))
    ) -> cpi_microdata
}

# Administered prices treatment
# Exclude administered and semi-administered prices
if (!TREATMENT$administered){
  cpi_microdata %>%
    filter(admin_price_indicator != 1) -> cpi_microdata
}

# Remove as outliers price-change observations which are larger in absolute 
# value than the 1-'TREATMENT$outlier_price_change'th percentile and smaller than
# the 'TREATMENT$outlier_price_change'th percentile 
if (TREATMENT$outlier_price_change>0){
cpi_microdata %>%
  group_by(EP) %>%
  mutate(
    trim_pc_upper = as.numeric(quantile(abs(price_log_diff), 1-TREATMENT$outlier_price_change, na.rm=T)),
    trim_pc_lower = as.numeric(quantile(abs(price_log_diff), TREATMENT$outlier_price_change, na.rm=T))
  ) %>%
  group_by(series_counter_number) %>%
  mutate(
    price_trim_upper = ifelse(!(abs(price_log_diff) <= trim_pc_upper | is.na(price_log_diff)), 1, 0),
    price_trim_lower = ifelse(!(abs(price_log_diff) >= trim_pc_lower | is.na(price_log_diff)), 1, 0)
  ) %>%
  ungroup() %>%
  filter(price_trim_lower == 0,
         price_trim_upper == 0) %>%
  select(-trim_pc_lower, -trim_pc_upper,
         -price_trim_lower, -price_trim_upper) -> cpi_microdata
}
