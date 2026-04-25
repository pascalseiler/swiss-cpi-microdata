# ------------------------------------------------------------------------------
# identify_price_series.R
# ------------------------------------------------------------------------------
# Identifies longitudinal price spells using date continuity.
# ------------------------------------------------------------------------------

message("Identifying price series")

###########################
## PRICE SERIES IDENTIFICATION
###########################  

if (TREATMENT$substitutions){

cpi_microdata <- cpi_microdata %>%
  arrange(EP, outlet, price_series, date) %>%
  group_by(EP, outlet, price_series) %>%
  mutate(
    # calculate time gap in months
    date_diff = as.numeric(date - lag(date)),
    # identify where a new spell starts:
    # A new spell starts if it's the first obs (is.na) OR the gap is > 31 days
    new_spell_flag = if_else(is.na(date_diff) | date_diff > 31, 1, 0),
  ) %>%
  # create your Boolean flag (True if it's the start of a new spell)
  mutate(
    series_counter_indicator = if_else(new_spell_flag == 1, TRUE, FALSE)
  ) %>%
  # create a unique ID for each spell
  mutate(
    series_counter_number = cur_group_id()
  ) %>%
  ungroup() %>%
  select(-date_diff, -new_spell_flag)

}

if (!TREATMENT$substitutions){

# identification: excluding substitution ----

# exclude also Covid imputations in 2020
# only some of the imputations are flagged at the micro level (often: code 7)
# but some of them are not (especially when the FSO uses LOCF on missing prices)
# use information provided in press releases on IP level and flag imputations 
# in 2020 globally for the respective IPs
covid_items <- read_csv2(paste0(PATH_INPUT, "/public/item_covid.csv"), show_col_types = FALSE) %>%
  rename(date = Date, covid_indicator = 3) %>% 
  mutate(date = as.Date(date, "%d.%m.%Y"))

cpi_microdata <- cpi_microdata %>%
  left_join(covid_items, by = c("date", "IP")) %>%
  mutate(
    # Clean up NAs and assign code 8 to external COVID flags
    covid_indicator = coalesce(as.numeric(covid_indicator), 0),
    replacement_code    = if_else(covid_indicator == 1 & replacement_code != 7, 8, replacement_code)
  )

cpi_microdata <- cpi_microdata %>%
  arrange(EP, outlet, price_series, date) %>%
  group_by(EP, outlet, price_series) %>%
  mutate(
    # Calculate time gap
    date_diff = as.numeric(date - lag(date)),
    # Start a new spell if ...
    # (A) Date gap > 31 days OR first observation
    # (B) replacement_code is a substitution (1, 2, 3, 7) or COVID imputation (8)
    subst_spell_flag = if_else(
      is.na(date_diff) | date_diff > 31 | replacement_code %in% c(1, 2, 3, 7, 8), 
      1, 0
    )
  ) %>%
  # Create the Boolean flag based on the trigger
  mutate(
    series_counter_indicator = if_else(subst_spell_flag == 1, TRUE, FALSE)
  ) %>%
  # Create the globally unique ID using the internal counter
  group_by(EP, outlet, price_series, subst_spell_flag) %>%
  mutate(
    series_counter_number = cur_group_id()
  ) %>%
  ungroup() %>%
  # Clean up temporary columns
  select(-date_diff, -subst_spell_flag, -covid_indicator)

rm(covid_items)

}
