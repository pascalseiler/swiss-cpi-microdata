# ------------------------------------------------------------------------------
# add_region_weights.R
# ------------------------------------------------------------------------------
# Adds regional CPI weights to the microdata.
# ------------------------------------------------------------------------------

message("Adding regional expenditure weights")

# basket LIK 2000
read_xlsx(paste0(PATH_INPUT,"/public/region_weights.xlsx"), sheet="LIK2000") %>%
  select(region = 1, region_weight = 2) %>%
  crossing(year = 2000:2005) %>%
  
  bind_rows(
    # basket LIK 2005
    read_xlsx(paste0(PATH_INPUT,"/public/region_weights.xlsx"), sheet="LIK2005") %>%
      select(region = 1, region_weight = 2) %>%
      crossing(year = 2006:2010),
    # basket LIK 2010
    read_xlsx(paste0(PATH_INPUT,"/public/region_weights.xlsx"), sheet="LIK2010") %>%
      select(region = 1, region_weight = 2) %>%
      crossing(year = 2011:2015),
    # basket LIK 2015
    read_xlsx(paste0(PATH_INPUT,"/public/region_weights.xlsx"), sheet="LIK2015") %>%
      select(region = 1, region_weight = 2) %>%
      crossing(year = 2016:2020),
    # basket LIK 2020
    read_xlsx(paste0(PATH_INPUT,"/public/region_weights.xlsx"), sheet="LIK2020") %>%
      select(region = 1, region_weight = 2) %>%
      crossing(year = 2021:2025),
  ) -> region_weights

# merge
cpi_microdata %>%
  left_join(region_weights, by = c("region" = "region", "year" = "year")) -> cpi_microdata

rm(region_weights)
gc()