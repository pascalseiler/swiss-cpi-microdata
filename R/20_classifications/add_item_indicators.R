# ------------------------------------------------------------------------------
# add_item_indicators.R
# ------------------------------------------------------------------------------
# Adds scanner, service, and index indicators using FSO metadata.
# ------------------------------------------------------------------------------

message("Adding item indicators")

# clean item metadata
item_meta <- readxl::read_excel(file.path(PATH_INPUT, "confidential/LIK-Positionen-ohne-Einzeldaten.xlsx")) %>%
  select(
    GP = 1,
    Scanner_07_08     = 8,
    Scanner_Add_04_10 = 9,
    Scanner_Add_04_12 = 10,
    Scanner_Add_12_16 = 11,
    ServiceBase       = 12,
    Service_Add_11    = 13,
    IndexBase         = 14,
    Index_Add_01_16   = 15,
    Index_Until_10    = 16
  ) %>%
  distinct()

# join and update indicators
cpi_microdata %>%
  left_join(item_meta, by = "GP") %>%
  mutate(
    
    # --- Scanner Indicator Logic ---
    scanner_indicator = case_when(
      date >= "2016-12-01" & Scanner_Add_12_16 == 1 ~ 1,
      date >= "2012-04-01" & Scanner_Add_04_12 == 1 ~ 1,
      date >= "2010-04-01" & Scanner_Add_04_10 == 1 ~ 1,
      date >= "2008-07-01" & Scanner_07_08     == 1 ~ 1,
      TRUE ~ 0
    ),
    
    # --- Index Indicator Logic ---
    # Convert NAs or empty strings to 0 immediately
    IndexBase = if_else(is.na(IndexBase) | IndexBase == "", 0, as.numeric(IndexBase)),
    index_indicator = case_when(
      date <= "2010-12-31" & Index_Until_10 == 1  ~ 1,
      date >= "2016-01-01" & Index_Add_01_16 == 1 ~ 1,
      # If the 'Until_10' or 'Add_16' flags are 1 but date doesn't match, force 0
      Index_Until_10 == 1 | Index_Add_01_16 == 1  ~ 0,
      # Otherwise, fall back to the base indicator
      TRUE ~ IndexBase
    ),
    
    # --- Service Indicator Logic ---
    ServiceBase = if_else(is.na(ServiceBase), 0, as.numeric(ServiceBase)),
    service_indicator = case_when(
      date >= "2011-01-01" & Service_Add_11 == 1 ~ 1,
      TRUE ~ ServiceBase
    )
  ) %>%
  
  # clean up the temporary metadata columns
  select(-Scanner_07_08, -Scanner_Add_04_10, -Scanner_Add_04_12, 
         -Scanner_Add_12_16, -Service_Add_11, -Index_Add_01_16, 
         -Index_Until_10, -IndexBase, -ServiceBase) -> cpi_microdata

# administered prices
read_xlsx(paste0(PATH_INPUT, "/public/item_administered.xlsx")) %>%
  pivot_longer(colnames(.)) %>%
  rename(year = 1, IP = 2) %>%
  filter(!is.na(IP)) %>%
  mutate(
    year = as.integer(year),
    admin_price_indicator = 1
  ) -> admin_price_indicator

cpi_microdata %>%
  left_join(admin_price_indicator, by = c("year", "IP")) %>%
  mutate(admin_price_indicator = ifelse(is.na(admin_price_indicator), 0, 1)) -> cpi_microdata

rm(admin_price_indicator)
rm(item_meta)
